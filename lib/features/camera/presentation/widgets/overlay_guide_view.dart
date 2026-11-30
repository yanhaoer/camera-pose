import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../../../../core/widgets/network_image_with_fallback.dart';

/// 参考图与虚线轮廓叠加交互层：
/// 支持「轮廓」模式（白色虚线人物轮廓指引）与「人像」模式（半透明原图叠图），
/// 均支持单指平移、双指缩放与旋转手势。
class OverlayGuideView extends StatefulWidget {
  final String? referenceImageUrl;
  final double opacity;
  final bool isVisible;
  final bool isContourMode; // true: 轮廓模式, false: 人像模式
  final VoidCallback onResetTransform;

  const OverlayGuideView({
    super.key,
    required this.referenceImageUrl,
    required this.opacity,
    this.isVisible = true,
    this.isContourMode = true,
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
              ..scale(_scale)
              ..rotateZ(_rotation),
            child: widget.isContourMode
                ? _buildContourOverlay(context)
                : _buildPortraitOverlay(context, isLocalFile),
          ),
        ),
      ),
    );
  }

  /// 轮廓模式：白色虚线人物轮廓 + 极轻透明底影
  Widget _buildContourOverlay(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Opacity(
      opacity: (widget.opacity + 0.35).clamp(0.3, 1.0),
      child: SizedBox(
        width: size.width * 0.62,
        height: size.height * 0.52,
        child: CustomPaint(
          painter: _DashedPoseContourPainter(),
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

/// 白色虚线人像姿势轮廓画笔（对标 AI 摄影虚线抠图轮廓效果）
class _DashedPoseContourPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();

    // 头部与长发轮廓
    path.moveTo(w * 0.48, h * 0.05);
    path.cubicTo(w * 0.56, h * 0.05, w * 0.60, h * 0.11, w * 0.58, h * 0.18);
    // 右肩与手臂自然垂落/叉腰
    path.cubicTo(w * 0.64, h * 0.21, w * 0.72, h * 0.26, w * 0.73, h * 0.36);
    path.cubicTo(w * 0.75, h * 0.44, w * 0.78, h * 0.49, w * 0.74, h * 0.53);
    // 右侧裙摆
    path.lineTo(w * 0.68, h * 0.51);
    path.cubicTo(w * 0.73, h * 0.59, w * 0.76, h * 0.66, w * 0.74, h * 0.70);
    path.lineTo(w * 0.58, h * 0.70);
    // 支撑腿（右腿直立）
    path.lineTo(w * 0.60, h * 0.88);
    path.cubicTo(w * 0.62, h * 0.93, w * 0.63, h * 0.96, w * 0.57, h * 0.96);
    path.lineTo(w * 0.52, h * 0.96);
    path.lineTo(w * 0.50, h * 0.70);
    // 抬起腿（俏皮后踢左腿）
    path.lineTo(w * 0.42, h * 0.70);
    path.cubicTo(w * 0.36, h * 0.76, w * 0.28, h * 0.79, w * 0.20, h * 0.77);
    path.cubicTo(w * 0.16, h * 0.76, w * 0.16, h * 0.71, w * 0.21, h * 0.70);
    path.cubicTo(w * 0.27, h * 0.71, w * 0.34, h * 0.68, w * 0.38, h * 0.63);
    // 左侧裙摆与腰线
    path.lineTo(w * 0.35, h * 0.61);
    path.cubicTo(w * 0.38, h * 0.52, w * 0.40, h * 0.44, w * 0.41, h * 0.38);
    // 左肩与长发回连头顶
    path.cubicTo(w * 0.36, h * 0.34, w * 0.36, h * 0.23, w * 0.40, h * 0.18);
    path.cubicTo(w * 0.39, h * 0.10, w * 0.42, h * 0.05, w * 0.48, h * 0.05);
    path.close();

    // 极轻内部半透明填充，增强人像边界感知
    final fillPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 白色虚线外轮廓描边
    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    _drawDashedPath(canvas, path, dashPaint, dashLength: 6, gapLength: 5);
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
  bool shouldRepaint(covariant _DashedPoseContourPainter oldDelegate) => false;
}
