import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../../../../core/widgets/network_image_with_fallback.dart';

/// 参考图与多姿态虚线轮廓叠加交互层：
/// 支持「轮廓」模式（根据模板自动匹配站姿/坐姿/半身/对镜/背影/双人白色虚线轮廓）
/// 与「人像」模式（半透明原图叠图），支持单指平移、双指缩放、旋转与水平镜像翻转。
class OverlayGuideView extends StatefulWidget {
  final String? referenceImageUrl;
  final double opacity;
  final bool isVisible;
  final bool isContourMode; // true: 轮廓模式, false: 人像模式
  final bool isMirrored; // 水平镜像翻转
  final String poseType; // 'standing', 'sitting', 'half_body', 'mirror', 'back_look', 'couple'
  final VoidCallback onResetTransform;

  const OverlayGuideView({
    super.key,
    required this.referenceImageUrl,
    required this.opacity,
    this.isVisible = true,
    this.isContourMode = true,
    this.isMirrored = false,
    this.poseType = 'standing',
    required this.onResetTransform,
  });

  @override
  State<OverlayGuideView> createState() => OverlayGuideViewState();
}

class OverlayGuideViewState extends State<OverlayGuideView> {
  // 手势状态
  Offset _offset = Offset.zero;
  double _scale = 1.0;
  double _rotation = 0.0;

  // 手势追踪临时变量
  late Offset _startOffset;
  late double _startScale;
  late double _startRotation;

  /// 供外部调用的重置姿势函数
  void resetTransform() {
    setState(() {
      _offset = Offset.zero;
      _scale = 1.0;
      _rotation = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) {
      return const SizedBox.shrink();
    }

    final isLocalFile = widget.referenceImageUrl != null &&
        !widget.referenceImageUrl!.startsWith('http://') &&
        !widget.referenceImageUrl!.startsWith('https://');

    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onScaleStart: (details) {
          _startOffset = _offset;
          _startScale = _scale;
          _startRotation = _rotation;
        },
        onScaleUpdate: (details) {
          setState(() {
            _offset = _startOffset + details.focalPointDelta;
            _scale = (_startScale * details.scale).clamp(0.4, 3.5);
            _rotation = _startRotation + details.rotation;
          });
        },
        child: Center(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..translate(_offset.dx, _offset.dy)
              ..scale(widget.isMirrored ? -_scale : _scale, _scale)
              ..rotateZ(_rotation),
            child: widget.isContourMode
                ? _buildContourOverlay(context)
                : _buildPortraitOverlay(context, isLocalFile),
          ),
        ),
      ),
    );
  }

  /// 轮廓模式：多姿态白色虚线人物轮廓 + 极轻透明底影
  Widget _buildContourOverlay(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Opacity(
      opacity: (widget.opacity + 0.35).clamp(0.3, 1.0),
      child: SizedBox(
        width: size.width * 0.65,
        height: size.height * 0.54,
        child: CustomPaint(
          painter: _DashedPoseContourPainter(poseType: widget.poseType),
        ),
      ),
    );
  }

  /// 人像模式：半透明参考图叠加
  Widget _buildPortraitOverlay(BuildContext context, bool isLocalFile) {
    if (widget.referenceImageUrl == null) {
      return const SizedBox.shrink();
    }

    return Opacity(
      opacity: widget.opacity.clamp(0.08, 1.0),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
          maxHeight: MediaQuery.of(context).size.height * 0.65,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.55),
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: isLocalFile
            ? Image.file(
                File(widget.referenceImageUrl!),
                fit: BoxFit.contain,
              )
            : NetworkImageWithFallback(
                imageUrl: widget.referenceImageUrl!,
                fit: BoxFit.contain,
              ),
      ),
    );
  }
}

/// 白色虚线人像姿势轮廓画笔（支持 standing / sitting / half_body / mirror / back_look / couple）
class _DashedPoseContourPainter extends CustomPainter {
  final String poseType;

  _DashedPoseContourPainter({required this.poseType});

  @override
  void paint(Canvas canvas, Size size) {
    final paths = _buildPathsForPose(size);

    final fillPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (final path in paths) {
      canvas.drawPath(path, fillPaint);
      _drawDashedPath(canvas, path, dashPaint, dashLength: 6, gapLength: 5);
    }
  }

  List<Path> _buildPathsForPose(Size size) {
    final w = size.width;
    final h = size.height;

    switch (poseType) {
      case 'sitting':
        return [_buildSittingPath(w, h)];
      case 'half_body':
        return [_buildHalfBodyPath(w, h)];
      case 'mirror':
        return [_buildMirrorPath(w, h)];
      case 'back_look':
        return [_buildBackLookPath(w, h)];
      case 'couple':
        return _buildCouplePaths(w, h);
      case 'standing':
      default:
        return [_buildStandingPath(w, h)];
    }
  }

  /// 1. 站立俏皮踢腿全身轮廓
  Path _buildStandingPath(double w, double h) {
    final path = Path();
    path.moveTo(w * 0.48, h * 0.05);
    path.cubicTo(w * 0.56, h * 0.05, w * 0.60, h * 0.11, w * 0.58, h * 0.18);
    path.cubicTo(w * 0.64, h * 0.21, w * 0.72, h * 0.26, w * 0.73, h * 0.36);
    path.cubicTo(w * 0.75, h * 0.44, w * 0.78, h * 0.49, w * 0.74, h * 0.53);
    path.lineTo(w * 0.68, h * 0.51);
    path.cubicTo(w * 0.73, h * 0.59, w * 0.76, h * 0.66, w * 0.74, h * 0.70);
    path.lineTo(w * 0.58, h * 0.70);
    path.lineTo(w * 0.60, h * 0.88);
    path.cubicTo(w * 0.62, h * 0.93, w * 0.63, h * 0.96, w * 0.57, h * 0.96);
    path.lineTo(w * 0.52, h * 0.96);
    path.lineTo(w * 0.50, h * 0.70);
    path.lineTo(w * 0.42, h * 0.70);
    path.cubicTo(w * 0.36, h * 0.76, w * 0.28, h * 0.79, w * 0.20, h * 0.77);
    path.cubicTo(w * 0.16, h * 0.76, w * 0.16, h * 0.71, w * 0.21, h * 0.70);
    path.cubicTo(w * 0.27, h * 0.71, w * 0.34, h * 0.68, w * 0.38, h * 0.63);
    path.lineTo(w * 0.35, h * 0.61);
    path.cubicTo(w * 0.38, h * 0.52, w * 0.40, h * 0.44, w * 0.41, h * 0.38);
    path.cubicTo(w * 0.36, h * 0.34, w * 0.36, h * 0.23, w * 0.40, h * 0.18);
    path.cubicTo(w * 0.39, h * 0.10, w * 0.42, h * 0.05, w * 0.48, h * 0.05);
    path.close();
    return path;
  }

  /// 2. 咖啡馆微侧坐姿捧杯轮廓
  Path _buildSittingPath(double w, double h) {
    final path = Path();
    path.moveTo(w * 0.42, h * 0.10);
    path.cubicTo(w * 0.52, h * 0.10, w * 0.56, h * 0.18, w * 0.53, h * 0.27);
    path.cubicTo(w * 0.60, h * 0.32, w * 0.66, h * 0.40, w * 0.66, h * 0.52);
    // 捧杯手臂向前延伸
    path.cubicTo(w * 0.74, h * 0.55, w * 0.78, h * 0.62, w * 0.72, h * 0.68);
    path.lineTo(w * 0.62, h * 0.68);
    // 坐姿大腿与交叠小腿
    path.cubicTo(w * 0.74, h * 0.72, w * 0.78, h * 0.78, w * 0.72, h * 0.86);
    path.lineTo(w * 0.65, h * 0.94);
    path.lineTo(w * 0.54, h * 0.94);
    path.lineTo(w * 0.56, h * 0.80);
    path.lineTo(w * 0.32, h * 0.78);
    path.cubicTo(w * 0.26, h * 0.76, w * 0.26, h * 0.62, w * 0.30, h * 0.48);
    path.cubicTo(w * 0.28, h * 0.34, w * 0.31, h * 0.26, w * 0.33, h * 0.24);
    path.cubicTo(w * 0.32, h * 0.15, w * 0.36, h * 0.10, w * 0.42, h * 0.10);
    path.close();
    return path;
  }

  /// 3. 半身特写/托腮情绪轮廓
  Path _buildHalfBodyPath(double w, double h) {
    final path = Path();
    path.moveTo(w * 0.50, h * 0.14);
    path.cubicTo(w * 0.62, h * 0.14, w * 0.68, h * 0.24, w * 0.65, h * 0.38);
    // 右肩与托腮手臂
    path.cubicTo(w * 0.76, h * 0.44, w * 0.82, h * 0.56, w * 0.80, h * 0.76);
    path.lineTo(w * 0.78, h * 0.92);
    path.lineTo(w * 0.22, h * 0.92);
    path.lineTo(w * 0.20, h * 0.72);
    // 左侧手臂抬起托腮线条
    path.cubicTo(w * 0.18, h * 0.54, w * 0.24, h * 0.44, w * 0.35, h * 0.38);
    path.cubicTo(w * 0.32, h * 0.24, w * 0.38, h * 0.14, w * 0.50, h * 0.14);
    path.close();
    return path;
  }

  /// 4. 试衣间对镜自拍挡脸轮廓
  Path _buildMirrorPath(double w, double h) {
    final path = Path();
    path.moveTo(w * 0.48, h * 0.08);
    path.cubicTo(w * 0.56, h * 0.08, w * 0.60, h * 0.15, w * 0.58, h * 0.22);
    // 举起手机遮脸手臂
    path.cubicTo(w * 0.66, h * 0.25, w * 0.70, h * 0.34, w * 0.66, h * 0.42);
    path.lineTo(w * 0.62, h * 0.56);
    // 胯部微顶S型
    path.cubicTo(w * 0.68, h * 0.64, w * 0.65, h * 0.74, w * 0.62, h * 0.94);
    path.lineTo(w * 0.53, h * 0.94);
    path.lineTo(w * 0.50, h * 0.68);
    // 前脚微曲点地
    path.lineTo(w * 0.41, h * 0.94);
    path.lineTo(w * 0.32, h * 0.94);
    path.cubicTo(w * 0.34, h * 0.72, w * 0.35, h * 0.58, w * 0.36, h * 0.46);
    path.cubicTo(w * 0.30, h * 0.42, w * 0.32, h * 0.30, w * 0.38, h * 0.22);
    path.cubicTo(w * 0.38, h * 0.14, w * 0.41, h * 0.08, w * 0.48, h * 0.08);
    path.close();
    return path;
  }

  /// 5. 海边/落日背影轻捋发丝轮廓
  Path _buildBackLookPath(double w, double h) {
    final path = Path();
    path.moveTo(w * 0.50, h * 0.08);
    path.cubicTo(w * 0.59, h * 0.08, w * 0.63, h * 0.17, w * 0.60, h * 0.26);
    // 右手抬起捋发丝
    path.cubicTo(w * 0.70, h * 0.22, w * 0.75, h * 0.30, w * 0.68, h * 0.39);
    path.lineTo(w * 0.65, h * 0.52);
    // 飘逸长裙摆
    path.cubicTo(w * 0.74, h * 0.68, w * 0.78, h * 0.84, w * 0.74, h * 0.92);
    path.lineTo(w * 0.26, h * 0.92);
    path.cubicTo(w * 0.24, h * 0.82, w * 0.28, h * 0.66, w * 0.36, h * 0.50);
    path.cubicTo(w * 0.33, h * 0.36, w * 0.35, h * 0.28, w * 0.40, h * 0.25);
    path.cubicTo(w * 0.38, h * 0.15, w * 0.42, h * 0.08, w * 0.50, h * 0.08);
    path.close();
    return path;
  }

  /// 6. 闺蜜/情侣双人贴贴轮廓
  List<Path> _buildCouplePaths(double w, double h) {
    final leftPerson = Path();
    leftPerson.moveTo(w * 0.34, h * 0.10);
    leftPerson.cubicTo(w * 0.43, h * 0.10, w * 0.47, h * 0.18, w * 0.45, h * 0.27);
    leftPerson.lineTo(w * 0.50, h * 0.40);
    leftPerson.lineTo(w * 0.48, h * 0.92);
    leftPerson.lineTo(w * 0.20, h * 0.92);
    leftPerson.cubicTo(w * 0.18, h * 0.62, w * 0.19, h * 0.38, w * 0.24, h * 0.28);
    leftPerson.cubicTo(w * 0.23, h * 0.16, w * 0.27, h * 0.10, w * 0.34, h * 0.10);
    leftPerson.close();

    final rightPerson = Path();
    rightPerson.moveTo(w * 0.64, h * 0.14);
    rightPerson.cubicTo(w * 0.73, h * 0.14, w * 0.77, h * 0.22, w * 0.75, h * 0.31);
    rightPerson.cubicTo(w * 0.82, h * 0.38, w * 0.82, h * 0.62, w * 0.78, h * 0.92);
    rightPerson.lineTo(w * 0.50, h * 0.92);
    rightPerson.lineTo(w * 0.50, h * 0.40);
    rightPerson.cubicTo(w * 0.52, h * 0.32, w * 0.54, h * 0.28, w * 0.55, h * 0.24);
    rightPerson.cubicTo(w * 0.54, h * 0.17, w * 0.58, h * 0.14, w * 0.64, h * 0.14);
    rightPerson.close();

    return [leftPerson, rightPerson];
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashLength,
    required double gapLength,
  }) {
    final ui.PathMetrics metrics = path.computeMetrics();
    for (final ui.PathMetric metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double next = distance + dashLength;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0.0, metric.length)),
          paint,
        );
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPoseContourPainter oldDelegate) {
    return oldDelegate.poseType != poseType;
  }
}
