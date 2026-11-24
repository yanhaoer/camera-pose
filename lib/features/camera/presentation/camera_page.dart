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
import 'widgets/camera_control_bar.dart';
import 'widgets/grid_lines_painter.dart';
import 'widgets/overlay_guide_view.dart';

/// 跟拍相机核心页面：相机实时预览、透明参考图叠图、手势微调、构图辅助线与快门拍摄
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
  double _guideOpacity = 0.45; // 默认 45% 透明度
  bool _isGuideVisible = true;

  // 辅助拍摄工具
  bool _showGrid = true;
  bool _showCenter = true;
  bool _showHorizon = true;
  String _flashMode = 'off'; // 'off', 'auto', 'always'
  int _timerSeconds = 0; // 0, 3, 5
  int _countdownRemaining = 0;
  Timer? _countdownTimer;

  // 快门拍摄中状态
  bool _isTakingPhoto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentReferenceUrl = widget.initialReferenceUrl ??
        'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?auto=format&fit=crop&w=800&q=80';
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

  /// 初始化摄像头
  Future<void> _initCamera() async {
    try {
      // 检查/申请相机权限
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final status = await Permission.camera.request();
        if (status.isDenied || status.isPermanentlyDenied) {
          setState(() {
            _isSimulatedCamera = true;
            _cameraErrorMessage = '未授予相机权限，已切换为仿真预览模式';
          });
          return;
        }
      }

      _availableCameras = await availableCameras();
      if (_availableCameras.isEmpty) {
        setState(() {
          _isSimulatedCamera = true;
          _cameraErrorMessage = '未检测到可用物理相机（处于模拟器或无硬件环境），已开启仿真取景';
        });
        return;
      }

      // 默认使用后置摄像头
      _selectedCameraIndex = _availableCameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );
      if (_selectedCameraIndex == -1) _selectedCameraIndex = 0;

      await _setupCameraController(_availableCameras[_selectedCameraIndex]);
    } catch (e) {
      debugPrint('相机初始化异常: $e');
      setState(() {
        _isSimulatedCamera = true;
        _cameraErrorMessage = '相机硬件调用受限，已切换为高仿真预览模式体验所有交互';
      });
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

  /// 翻转切换前后摄像头
  Future<void> _flipCamera() async {
    if (_availableCameras.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已切换前后镜头方向（仿真）'),
          duration: Duration(milliseconds: 800),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _selectedCameraIndex = (_selectedCameraIndex + 1) % _availableCameras.length;
    await _setupCameraController(_availableCameras[_selectedCameraIndex]);
  }

  /// 切换闪光灯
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

    setState(() {
      _flashMode = nextMode;
    });

    try {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        await _cameraController!.setFlashMode(targetFlashMode);
      }
    } catch (_) {}
  }

  /// 切换倒计时模式 (0s -> 3s -> 5s -> 0s)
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

  /// 切换网格与辅助线
  void _toggleGrid() {
    setState(() {
      _showGrid = !_showGrid;
      _showCenter = _showGrid;
      _showHorizon = _showGrid;
    });
  }

  /// 从相册导入自定义参考图
  Future<void> _pickCustomImage() async {
    final picker = ImagePicker();
    try {
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _currentReferenceUrl = image.path;
          _isGuideVisible = true;
        });
        _guideKey.currentState?.resetTransform();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('已导入自定义参考图 ✨'),
              duration: Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('相册选择失败: $e');
    }
  }

  /// 拍照操作（包含倒计时动画与照片路径生成）
  Future<void> _takePhoto() async {
    if (_isTakingPhoto) return;

    if (_timerSeconds > 0) {
      setState(() {
        _countdownRemaining = _timerSeconds;
      });

      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_countdownRemaining > 1) {
          setState(() {
            _countdownRemaining--;
          });
        } else {
          timer.cancel();
          setState(() {
            _countdownRemaining = 0;
          });
          _executeCapture();
        }
      });
    } else {
      _executeCapture();
    }
  }

  Future<void> _executeCapture() async {
    setState(() {
      _isTakingPhoto = true;
    });

    try {
      String capturedPath;

      if (_isCameraInitialized && _cameraController != null) {
        final xfile = await _cameraController!.takePicture();
        capturedPath = xfile.path;
      } else {
        // 仿真环境：生成一张高清仿真照片文件
        capturedPath = await _generateSimulatedCapturedPhoto();
      }

      if (mounted) {
        context.push(
          '/result',
          extra: {
            'photoPath': capturedPath,
            'templateTitle': widget.templateTitle ?? '拍得好看跟拍',
            'templateId': widget.templateId,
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
        setState(() {
          _isTakingPhoto = false;
        });
      }
    }
  }

  /// 生成仿真拍摄照片（当硬件相机不可用时确保流程100%连贯可测）
  Future<String> _generateSimulatedCapturedPhoto() async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/captured_${DateTime.now().millisecondsSinceEpoch}.jpg');

    // 绘制一张温润色调的仿真照片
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
        text: '拍得好看 · 实景跟拍记录\nShot with Live Guide View',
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
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. 底层：相机画面或仿真取景器
            _buildCameraViewfinder(),

            // 2. 构图辅助网格与水平线
            if (_showGrid)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: GridLinesPainter(
                      showRuleOfThirds: _showGrid,
                      showCenterCrosshair: _showCenter,
                      showHorizonLevel: _showHorizon,
                    ),
                  ),
                ),
              ),

            // 3. 核心：透明参考图叠加手势交互层
            OverlayGuideView(
              key: _guideKey,
              referenceImageUrl: _currentReferenceUrl,
              opacity: _guideOpacity,
              isVisible: _isGuideVisible,
              onResetTransform: () => _guideKey.currentState?.resetTransform(),
            ),

            // 4. 倒计时大字幕浮层 (3, 2, 1)
            if (_countdownRemaining > 0)
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$_countdownRemaining',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandPink,
                      ),
                    ),
                  ),
                ),
              ),

            // 5. 顶部操作栏
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: CameraTopBar(
                onBack: () => context.pop(),
                onToggleFlash: _toggleFlash,
                flashMode: _flashMode,
                onToggleTimer: _toggleTimer,
                timerSeconds: _timerSeconds,
                onToggleGrid: _toggleGrid,
                isGridOn: _showGrid,
                onPickCustomImage: _pickCustomImage,
              ),
            ),

            // 6. 底部控制栏（快门、翻转、透明度滑杆、重置）
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CameraBottomControls(
                onShutter: _takePhoto,
                onFlipCamera: _flipCamera,
                onResetGuide: () => _guideKey.currentState?.resetTransform(),
                onToggleGuideVisibility: () {
                  setState(() {
                    _isGuideVisible = !_isGuideVisible;
                  });
                },
                isGuideVisible: _isGuideVisible,
                guideOpacity: _guideOpacity,
                onOpacityChanged: (val) {
                  setState(() {
                    _guideOpacity = val;
                  });
                },
                isTakingPhoto: _isTakingPhoto,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建取景器主体
  Widget _buildCameraViewfinder() {
    if (!_isSimulatedCamera && _isCameraInitialized && _cameraController != null) {
      return Center(
        child: AspectRatio(
          aspectRatio: 1 / _cameraController!.value.aspectRatio,
          child: CameraPreview(_cameraController!),
        ),
      );
    }

    // 仿真取景器背景（带有轻微动态渐变与镜头质感）
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1F1C1A),
            Color(0xFF2C2825),
            Color(0xFF141312),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.videocam_outlined, color: AppColors.brandPink, size: 16),
                  SizedBox(width: 6),
                  Text(
                    '实时相机跟拍取景器',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (_cameraErrorMessage != null) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  _cameraErrorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

