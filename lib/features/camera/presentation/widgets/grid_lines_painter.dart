import 'package:flutter/material.dart';

/// 构图辅助网格画笔：三分构图线、中心十字准星与地平线水平仪
class GridLinesPainter extends CustomPainter {
  final bool showRuleOfThirds;
  final bool showCenterCrosshair;
  final bool showHorizonLevel;

  GridLinesPainter({
    this.showRuleOfThirds = true,
    this.showCenterCrosshair = true,
    this.showHorizonLevel = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 柔和白半透明画笔
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final centerPaint = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final horizonPaint = Paint()
      ..color = const Color(0xFFF0D5BA).withOpacity(0.85) // 暖金水平线
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // 1. 三分构图网格 (Rule of thirds)
    if (showRuleOfThirds) {
      final oneThirdW = size.width / 3;
      final twoThirdW = size.width * 2 / 3;
      final oneThirdH = size.height / 3;
      final twoThirdH = size.height * 2 / 3;

      // 两条竖线
      canvas.drawLine(Offset(oneThirdW, 0), Offset(oneThirdW, size.height), gridPaint);
      canvas.drawLine(Offset(twoThirdW, 0), Offset(twoThirdW, size.height), gridPaint);

      // 两条横线
      canvas.drawLine(Offset(0, oneThirdH), Offset(size.width, oneThirdH), gridPaint);
      canvas.drawLine(Offset(0, twoThirdH), Offset(size.width, twoThirdH), gridPaint);
    }

    // 2. 中心准星辅助线
    if (showCenterCrosshair) {
      final centerX = size.width / 2;
      final centerY = size.height / 2;
      const crossSize = 16.0;

      canvas.drawLine(
        Offset(centerX - crossSize, centerY),
        Offset(centerX + crossSize, centerY),
        centerPaint,
      );
      canvas.drawLine(
        Offset(centerX, centerY - crossSize),
        Offset(centerX, centerY + crossSize),
        centerPaint,
      );

      // 中心小圆点
      canvas.drawCircle(Offset(centerX, centerY), 2, centerPaint);
    }

    // 3. 地平线水平辅助线
    if (showHorizonLevel) {
      final centerY = size.height / 2;
      const markLength = 36.0;

      // 屏幕两侧的水平对齐刻度
      canvas.drawLine(
        Offset(20, centerY),
        Offset(20 + markLength, centerY),
        horizonPaint,
      );
      canvas.drawLine(
        Offset(size.width - 20 - markLength, centerY),
        Offset(size.width - 20, centerY),
        horizonPaint,
      );

      // 中间虚线指示
      final dashPaint = Paint()
        ..color = const Color(0xFFF0D5BA).withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      double startX = 20 + markLength + 10;
      final endX = size.width - 20 - markLength - 10;
      while (startX < endX) {
        canvas.drawLine(Offset(startX, centerY), Offset(startX + 8, centerY), dashPaint);
        startX += 16;
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridLinesPainter oldDelegate) {
    return oldDelegate.showRuleOfThirds != showRuleOfThirds ||
        oldDelegate.showCenterCrosshair != showCenterCrosshair ||
        oldDelegate.showHorizonLevel != showHorizonLevel;
  }
}

