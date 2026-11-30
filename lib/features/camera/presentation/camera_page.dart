import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/color_matrix_filters.dart';
import '../../../core/widgets/network_image_with_fallback.dart';
import '../../../shared/data/mock_data.dart';
import 'widgets/camera_control_bar.dart';
import 'widgets/grid_lines_painter.dart';
import 'widgets/overlay_guide_view.dart';

/// 跟拍相机核心页面：对标 AI 摄影界面（顶部 AI 摄影胶囊、左上角参考图 PiP、右侧竖向工具栏、轮廓/人像双模、变焦与快门）
class CameraPage extends StatefulWidget {
  final String? initialReferenceUrl;
  final String? templateId;
  final String? templateTitle;

  const CameraPage({
    super.key,
    this.initialReferenceUrl,
    this.templateId,
    this.templateTitle,
  });

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  // 相机控制器与设备列表
  CameraController? _cameraController;
  List<CameraDescription> _availableCameras = [];
  int _selectedCameraIndex = 0;
  bool _isCameraInitialized = false;
  bool _isSimulatedCamera = false;
  String? _cameraErrorMessage;

  // 参考图与叠图状态
  final GlobalKey<OverlayGuideViewState> _guideKey = GlobalKey<OverlayGuideViewState>();
  String? _currentReferenceUrl;
  String? _currentTemplateTitle;
  String? _currentTemplateId;
  double _guideOpacity = 0.45;
  bool _isGuideVisible = true;
  bool _isContourMode = true; // true: 轮廓, false: 人像

  // 辅助拍摄与右侧工具栏状态
  bool _showAids = true;
  bool _showGrid = true;
  bool _showTemplateAdjust = false;
  bool _showFilterStrip = false;
  bool _beautyOn = false;
  String _selectedFilter = '自然原图';
  double _selectedZoom = 1.0;

  String _flashMode = 'off';
  int _timerSeconds = 0;
  int _countdownRemaining = 0;
  Timer? _countdownTimer;

  // 快门拍摄中状态
  bool _isTakingPhoto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentReferenceUrl = widget.initialReferenceUrl ?? MockData.templates.first.referenceImageUrl;
    _currentTemplateTitle = widget.templateTitle ?? MockData.templates.first.title;
    _currentTemplateId = widget.templateId ?? MockData.templates.first.id;
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cameraController = _cameraController;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final status = await Permission.camera.request();
        if (status.isDenied || status.isPermanentlyDenied) {
          setState(() {
            _isSimulatedCamera = true;
            _cameraErrorMessage = '未授予相机权限，已切换为仿真取景';
          });
          return;
        }
      }

      _availableCameras = await availableCameras();
      if (_availableCameras.isEmpty) {
        setState(() {
          _isSimulatedCamera = true;
          _cameraErrorMessage = '未检测到物理相机，已开启仿真取景模式';
        });
        return;
      }

      _selectedCameraIndex = _availableCameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );
      if (_selectedCameraIndex == -1) _selectedCameraIndex = 0;

      await _setupCameraController(_availableCameras[_selectedCameraIndex]);
    } catch (e) {
      debugPrint('相机初始化异常: $e');
      if (mounted) {
        setState(() {
          _isSimulatedCamera = true;
          _cameraErrorMessage = '仿真取景模式';
        });
      }
    }
  }

  Future<void> _setupCameraController(CameraDescription cameraDescription) async {
    final oldController = _cameraController;
    if (oldController != null) {
      _cameraController = null;
      await oldController.dispose();
    }

    final newController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await newController.initialize();
      if (mounted) {
        setState(() {
          _cameraController = newController;
          _isCameraInitialized = true;
          _isSimulatedCamera = false;
        });
      }
    } catch (e) {
      debugPrint('无法初始化相机控制器: $e');
      if (mounted) {
        setState(() {
          _isSimulatedCamera = true;
        });
      }
    }
  }

  Future<void> _flipCamera() async {
    if (_availableCameras.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已切换前后镜头（仿真）'),
          duration: Duration(milliseconds: 800),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _selectedCameraIndex = (_selectedCameraIndex + 1) % _availableCameras.length;
    await _setupCameraController(_availableCameras[_selectedCameraIndex]);
  }

  Future<void> _toggleFlash() async {
    String nextMode;
    FlashMode targetFlashMode;

    if (_flashMode == 'off') {
      nextMode = 'auto';
      targetFlashMode = FlashMode.auto;
    } else if (_flashMode == 'auto') {
      nextMode = 'always';
      targetFlashMode = FlashMode.always;
    } else {
      nextMode = 'off';
      targetFlashMode = FlashMode.off;
    }

    setState(() => _flashMode = nextMode);

    try {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        await _cameraController!.setFlashMode(targetFlashMode);
      }
    } catch (_) {}
  }

  void _toggleTimer() {
    setState(() {
      if (_timerSeconds == 0) {
        _timerSeconds = 3;
      } else if (_timerSeconds == 3) {
        _timerSeconds = 5;
      } else {
        _timerSeconds = 0;
      }
    });
  }

  Future<void> _setZoom(double zoom) async {
    setState(() => _selectedZoom = zoom);
    try {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        await _cameraController!.setZoomLevel(zoom.clamp(1.0, 4.0));
      }
    } catch (_) {}
  }

  Future<void> _pickCustomImage() async {
    final picker = ImagePicker();
    try {
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _currentReferenceUrl = image.path;
          _currentTemplateTitle = '自定义参考图';
          _isGuideVisible = true;
          _isContourMode = false;
        });
        _guideKey.currentState?.resetTransform();
      }
    } catch (e) {
      debugPrint('相册选择失败: $e');
    }
  }

  /// 打开姿势库底部弹窗
  void _showPoseLibrarySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '选择姿势模板',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _pickCustomImage();
                      },
                      icon: const Icon(Icons.add_photo_alternate_outlined, color: Color(0xFFE8C96B), size: 18),
                      label: const Text('从相册导入', style: TextStyle(color: Color(0xFFE8C96B), fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: MockData.templates.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, index) {
                      final tpl = MockData.templates[index];
                      final isSelected = tpl.id == _currentTemplateId;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentReferenceUrl = tpl.referenceImageUrl;
                            _currentTemplateTitle = tpl.title;
                            _currentTemplateId = tpl.id;
                            _isGuideVisible = true;
                          });
                          _guideKey.currentState?.resetTransform();
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          width: 96,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFE8C96B) : Colors.white24,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              NetworkImageWithFallback(imageUrl: tpl.coverUrl, fit: BoxFit.cover),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  color: Colors.black.withOpacity(0.6),
                                  child: Text(
                                    tpl.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 拍照操作
  Future<void> _takePhoto() async {
    if (_isTakingPhoto) return;

    if (_timerSeconds > 0) {
      setState(() => _countdownRemaining = _timerSeconds);
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_countdownRemaining > 1) {
          setState(() => _countdownRemaining--);
        } else {
          timer.cancel();
          setState(() => _countdownRemaining = 0);
          _executeCapture();
        }
      });
    } else {
      _executeCapture();
    }
  }

  Future<void> _executeCapture() async {
    setState(() => _isTakingPhoto = true);

    try {
      String capturedPath;
      if (_isCameraInitialized && _cameraController != null) {
        final xfile = await _cameraController!.takePicture();
        capturedPath = xfile.path;
      } else {
        capturedPath = await _generateSimulatedCapturedPhoto();
      }

      if (mounted) {
        context.push(
          '/result',
          extra: {
            'photoPath': capturedPath,
            'templateTitle': _currentTemplateTitle ?? 'AI 摄影跟拍',
            'templateId': _currentTemplateId,
          },
        );
      }
    } catch (e) {
      debugPrint('拍照错误: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('拍摄失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTakingPhoto = false);
      }
    }
  }

  Future<String> _generateSimulatedCapturedPhoto() async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/captured_${DateTime.now().millisecondsSinceEpoch}.jpg');

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 1080, 1440));
    final bgPaint = Paint()..color = const Color(0xFFF4ECE4);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 1080, 1440), bgPaint);

    final softSunPaint = Paint()
      ..color = const Color(0xFFF9D8BF).withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 120);
    canvas.drawCircle(const Offset(540, 600), 400, softSunPaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: '拍得好看 · AI 摄影跟拍记录\nShot with Live Guide View',
        style: TextStyle(
          color: Color(0xFF4A4441),
          fontSize: 36,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: 800);
    textPainter.paint(canvas, const Offset(140, 700));

    final picture = recorder.endRecording();
    final img = await picture.toImage(1080, 1440);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    if (byteData != null) {
      await file.writeAsBytes(byteData.buffer.asUint8List());
    }

    return file.path;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveFilter = _beautyOn && _selectedFilter == '自然原图' ? '日系清新' : _selectedFilter;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. 底层取景器（支持实时滤镜渲染）
              ColorFiltered(
                colorFilter: ColorMatrixFilters.getColorFilter(effectiveFilter),
                child: _buildCameraViewfinder(),
              ),

              // 2. 构图辅助网格与水平线
              if (_showGrid)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: GridLinesPainter(
                        showRuleOfThirds: _showGrid,
                        showCenterCrosshair: _showAids,
                        showHorizonLevel: _showAids,
                      ),
                    ),
                  ),
                ),

              // 3. 中央可手势调整的参考轮廓 / 半透明人像叠加
              OverlayGuideView(
                key: _guideKey,
                referenceImageUrl: _currentReferenceUrl,
                opacity: _guideOpacity,
                isVisible: _isGuideVisible,
                isContourMode: _isContourMode,
                onResetTransform: () => _guideKey.currentState?.resetTransform(),
              ),

              // 4. 倒计时大字幕浮层
              if (_countdownRemaining > 0)
                Center(
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.55),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$_countdownRemaining',
                        style: const TextStyle(
                          fontSize: 58,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFE8C96B),
                        ),
                      ),
                    ),
                  ),
                ),

              // 5. 顶部栏：关闭按钮 + 居中「AI 摄影」胶囊
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.32),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/ai-assistant'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white.withOpacity(0.16)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.center_focus_strong_outlined, color: Colors.white, size: 15),
                            SizedBox(width: 5),
                            Text(
                              'AI 摄影',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 6. 左上角参考图画中画浮窗 (PiP)
              Positioned(
                top: 62,
                left: 14,
                child: ReferencePipCard(
                  imageUrl: _currentReferenceUrl,
                  onTap: _showPoseLibrarySheet,
                ),
              ),

              // 7. 右侧竖向工具栏
              Positioned(
                top: 14,
                right: 10,
                child: CameraRightSidebar(
                  timerSeconds: _timerSeconds,
                  showAids: _showAids,
                  showGrid: _showGrid,
                  showTemplateAdjust: _showTemplateAdjust,
                  showFilterStrip: _showFilterStrip,
                  beautyOn: _beautyOn,
                  flashMode: _flashMode,
                  onTapHelpShoot: _toggleTimer,
                  onTapAids: () => setState(() => _showAids = !_showAids),
                  onTapComposition: () => setState(() => _showGrid = !_showGrid),
                  onTapAdjustTemplate: () {
                    setState(() {
                      _showTemplateAdjust = !_showTemplateAdjust;
                      if (_showTemplateAdjust) _showFilterStrip = false;
                    });
                  },
                  onTapFilter: () {
                    setState(() {
                      _showFilterStrip = !_showFilterStrip;
                      if (_showFilterStrip) _showTemplateAdjust = false;
                    });
                  },
                  onTapBeauty: () => setState(() => _beautyOn = !_beautyOn),
                  onTapMore: _toggleFlash,
                ),
              ),

              // 8. 底部控制栈：变焦、姿势库/快门/姿势推荐、轮廓|人像切换
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CameraBottomControls(
                  selectedZoom: _selectedZoom,
                  onZoomChanged: _setZoom,
                  onShutter: _takePhoto,
                  onOpenPoseLibrary: _showPoseLibrarySheet,
                  onOpenPoseRecommend: () => context.push('/ai-assistant'),
                  onFlipCamera: _flipCamera,
                  onOpenGallery: () => context.push('/album'),
                  isContourMode: _isContourMode,
                  onModeChanged: (isContour) {
                    setState(() {
                      _isContourMode = isContour;
                      _isGuideVisible = true;
                    });
                  },
                  isTakingPhoto: _isTakingPhoto,
                  showTemplateAdjust: _showTemplateAdjust,
                  isGuideVisible: _isGuideVisible,
                  guideOpacity: _guideOpacity,
                  onToggleGuideVisibility: () => setState(() => _isGuideVisible = !_isGuideVisible),
                  onOpacityChanged: (val) => setState(() => _guideOpacity = val),
                  onResetGuide: () => _guideKey.currentState?.resetTransform(),
                  showFilterStrip: _showFilterStrip,
                  selectedFilter: _selectedFilter,
                  onFilterSelected: (name) => setState(() => _selectedFilter = name),
                  thumbnailUrl: _currentReferenceUrl,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraViewfinder() {
    if (!_isSimulatedCamera && _isCameraInitialized && _cameraController != null) {
      return Center(
        child: Transform.scale(
          scale: _selectedZoom,
          child: AspectRatio(
            aspectRatio: 1 / _cameraController!.value.aspectRatio,
            child: CameraPreview(_cameraController!),
          ),
        ),
      );
    }

    // 仿真取景器（无物理摄像头时的沉浸式暖调景深背景）
    return Transform.scale(
      scale: _selectedZoom,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2B2823),
              Color(0xFF3A352E),
              Color(0xFF1A1816),
            ],
          ),
        ),
        child: Align(
          alignment: const Alignment(0, 0.42),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _cameraErrorMessage ?? '实时相机跟拍取景器',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
        ),
      ),
    );
  }
}
