import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';

/// 宣纸纤维纹理叠加层
/// 静态绘制（shouldRepaint → false），作为 IgnorePointer 最顶层覆盖
class XuanPaperPainter extends CustomPainter {
  XuanPaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(31415);

    // 水平纤维线（80-120条）
    final hFiberPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final hFiberCount = 80 + random.nextInt(41);
    for (int i = 0; i < hFiberCount; i++) {
      final y = random.nextDouble() * size.height;
      final startX = random.nextDouble() * size.width * 0.3;
      final endX = startX + random.nextDouble() * size.width * 0.5 + size.width * 0.1;

      hFiberPaint
        ..color = InkColors.su.withValues(
          alpha: 0.015 + random.nextDouble() * 0.01,
        )
        ..strokeWidth = 0.3 + random.nextDouble() * 0.5;

      final path = Path();
      path.moveTo(startX, y);
      // 微弯的纤维
      final midX = (startX + endX) / 2;
      final midY = y + (random.nextDouble() - 0.5) * 2;
      path.quadraticBezierTo(midX, midY, endX.clamp(0, size.width), y + (random.nextDouble() - 0.5) * 1);
      canvas.drawPath(path, hFiberPaint);
    }

    // 垂直纤维（15-25条，交叉纹理）
    final vFiberCount = 15 + random.nextInt(11);
    for (int i = 0; i < vFiberCount; i++) {
      final x = random.nextDouble() * size.width;
      final startY = random.nextDouble() * size.height * 0.3;
      final endY = startY + random.nextDouble() * size.height * 0.4 + size.height * 0.1;

      hFiberPaint
        ..color = InkColors.su.withValues(
          alpha: 0.012 + random.nextDouble() * 0.008,
        )
        ..strokeWidth = 0.3 + random.nextDouble() * 0.4;

      final path = Path();
      path.moveTo(x, startY);
      final midY = (startY + endY) / 2;
      final midX = x + (random.nextDouble() - 0.5) * 2;
      path.quadraticBezierTo(midX, midY, x + (random.nextDouble() - 0.5) * 1, endY.clamp(0, size.height));
      canvas.drawPath(path, hFiberPaint);
    }

    // 散点（纸面瑕疵，40-60个）
    final spotPaint = Paint()..style = PaintingStyle.fill;
    final spotCount = 40 + random.nextInt(21);
    for (int i = 0; i < spotCount; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final r = 0.3 + random.nextDouble() * 0.8;

      spotPaint.color = InkColors.su.withValues(
        alpha: 0.01 + random.nextDouble() * 0.015,
      );

      canvas.drawCircle(Offset(x, y), r, spotPaint);
    }

    // 径向渐变暗角（边缘 xuan α=0.15）
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.85,
        colors: [
          Colors.transparent,
          InkColors.xuan.withValues(alpha: 0.15),
        ],
        stops: const [0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), vignettePaint);
  }

  @override
  bool shouldRepaint(covariant XuanPaperPainter oldDelegate) => false;
}
