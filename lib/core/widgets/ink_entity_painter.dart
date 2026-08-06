import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';

/// 水墨AI实体 — 云/浪/山形态变幻的抽象存在
/// 三层叠加：外层浓墨、中层黛色、核心青墨
/// 30s 主循环形态变幻 + 6s 呼吸 + 回复脉冲
class InkEntityPainter extends CustomPainter {
  /// 主形态循环进度 0.0-1.0（30s 周期）
  final double morphProgress;

  /// 呼吸进度 0.0-1.0（6s 周期）
  final double breathProgress;

  /// 回复脉冲强度 0.0-1.0（禅师回复时）
  final double responseIntensity;

  InkEntityPainter({
    required this.morphProgress,
    required this.breathProgress,
    this.responseIntensity = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height * 0.45;
    final baseRadius = size.width * 0.28;

    // 呼吸缩放
    final breathScale = 1.0 + sin(breathProgress * 2 * pi) * 0.06;
    // 回复脉冲额外放大
    final pulseScale = 1.0 + responseIntensity * 0.15;
    final scale = breathScale * pulseScale;

    // 外层（浓墨 α=0.15, blur=25）
    _drawEntityLayer(
      canvas,
      centerX: centerX,
      centerY: centerY,
      radius: baseRadius * 1.3 * scale,
      color: InkColors.moNong.withValues(alpha: 0.15 + responseIntensity * 0.05),
      blurRadius: 25,
      controlPointCount: 8,
      deformAmount: 0.35,
      phaseOffset: 0,
    );

    // 中层（黛色 α=0.25, blur=15）
    _drawEntityLayer(
      canvas,
      centerX: centerX,
      centerY: centerY,
      radius: baseRadius * 1.0 * scale,
      color: InkColors.dai.withValues(alpha: 0.25 + responseIntensity * 0.08),
      blurRadius: 15,
      controlPointCount: 7,
      deformAmount: 0.25,
      phaseOffset: 0.3,
    );

    // 核心（青墨 α=0.35, blur=8）
    _drawEntityLayer(
      canvas,
      centerX: centerX,
      centerY: centerY,
      radius: baseRadius * 0.65 * scale,
      color: InkColors.moQing.withValues(alpha: 0.35 + responseIntensity * 0.1),
      blurRadius: 8,
      controlPointCount: 6,
      deformAmount: 0.18,
      phaseOffset: 0.6,
    );

    // 边缘金色微粒
    _drawGoldParticles(canvas, centerX, centerY, baseRadius * 1.2 * scale, size);
  }

  void _drawEntityLayer(
    Canvas canvas, {
    required double centerX,
    required double centerY,
    required double radius,
    required Color color,
    required double blurRadius,
    required int controlPointCount,
    required double deformAmount,
    required double phaseOffset,
  }) {
    final path = Path();
    final points = <Offset>[];

    // 形态混合系数
    // 云（0.0-0.33）→ 浪（0.33-0.66）→ 山（0.66-1.0）
    for (int i = 0; i < controlPointCount; i++) {
      final angle = (i / controlPointCount) * 2 * pi - pi / 2;
      final t = morphProgress;

      // 基础半径变形
      double deform;
      if (t < 0.33) {
        // 云：水平展开，垂直压缩
        final cloudT = t / 0.33;
        final hStretch = 1.0 + 0.3 * sin(angle * 2) * cloudT;
        final vCompress = 1.0 - 0.15 * cos(angle) * cloudT;
        deform = sin(angle * 3 + phaseOffset * pi + t * pi * 2) * deformAmount * hStretch * vCompress;
      } else if (t < 0.66) {
        // 浪：波浪起伏轮廓
        final waveT = (t - 0.33) / 0.33;
        final wave = sin(angle * 4 + t * pi * 3 + phaseOffset * pi) * 0.3 * waveT;
        deform = (sin(angle * 2 + phaseOffset * pi + t * pi * 2) * deformAmount + wave);
      } else {
        // 山：上方尖峰，下方平缓
        final mountT = (t - 0.66) / 0.34;
        final peak = (angle > -pi * 0.8 && angle < -pi * 0.2)
            ? 0.3 * mountT * (1 + sin(angle * 5 + phaseOffset * pi))
            : 0.0;
        deform = sin(angle * 2 + phaseOffset * pi + t * pi * 2) * deformAmount * (1 - mountT * 0.3) + peak;
      }

      // 添加呼吸微动
      deform += sin(breathProgress * 2 * pi + i * 0.8) * 0.04;

      final r = radius * (1 + deform);
      points.add(Offset(
        centerX + cos(angle) * r,
        centerY + sin(angle) * r,
      ));
    }

    // 平滑闭合曲线
    if (points.isEmpty) return;
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length; i++) {
      final p0 = points[i];
      final p1 = points[(i + 1) % points.length];
      final cpX = (p0.dx + p1.dx) / 2;
      final cpY = (p0.dy + p1.dy) / 2;
      path.quadraticBezierTo(p0.dx, p0.dy, cpX, cpY);
    }
    path.close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurRadius);

    canvas.drawPath(path, paint);
  }

  void _drawGoldParticles(
    Canvas canvas,
    double centerX,
    double centerY,
    double radius,
    Size size,
  ) {
    final random = Random(42);
    final particleCount = 8 + (responseIntensity * 8).toInt();
    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (int i = 0; i < particleCount; i++) {
      final angle = (i / particleCount) * 2 * pi +
          morphProgress * pi * 0.5 +
          sin(breathProgress * 2 * pi + i) * 0.3;
      final dist = radius * (0.85 + random.nextDouble() * 0.35);
      final x = centerX + cos(angle) * dist;
      final y = centerY + sin(angle) * dist;

      // 闪烁
      final flicker = 0.5 + sin(breathProgress * 2 * pi * 3 + i * 1.5) * 0.5;
      paint
        ..color = InkColors.liujin.withValues(
          alpha: (0.15 + responseIntensity * 0.2) * flicker,
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + random.nextDouble() * 3);

      canvas.drawCircle(
        Offset(x, y),
        1.0 + random.nextDouble() * 1.5,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant InkEntityPainter oldDelegate) =>
      morphProgress != oldDelegate.morphProgress ||
      breathProgress != oldDelegate.breathProgress ||
      responseIntensity != oldDelegate.responseIntensity;
}
