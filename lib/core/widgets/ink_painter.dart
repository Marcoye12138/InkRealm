import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';

/// 水墨粒子 — 用于各种水墨动效
class InkParticle {
  Offset position;
  double radius;
  double opacity;
  double velocity;
  double angle;

  InkParticle({
    required this.position,
    required this.radius,
    required this.opacity,
    required this.velocity,
    required this.angle,
  });
}

/// 墨池涟漪绘制器
class InkPoolPainter extends CustomPainter {
  final double progress;
  final List<Offset> ripples;
  final double animValue;

  InkPoolPainter({
    required this.progress,
    required this.ripples,
    required this.animValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.35;

    // 墨池底色
    final poolPaint = Paint()
      ..color = InkColors.moNong.withValues(alpha: 0.8 + progress * 0.2)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, maxRadius, poolPaint);

    // 墨色光泽（金粉效果）
    if (progress > 0.3) {
      final shimmerPaint = Paint()
        ..color = InkColors.liujin.withValues(alpha: 0.1 + progress * 0.15)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      final random = Random(42);
      for (int i = 0; i < (progress * 12).toInt(); i++) {
        final dx = center.dx + (random.nextDouble() - 0.5) * maxRadius * 1.4;
        final dy = center.dy + (random.nextDouble() - 0.5) * maxRadius * 1.4;
        final dist = (Offset(dx, dy) - center).distance;
        if (dist < maxRadius) {
          canvas.drawCircle(
            Offset(dx, dy),
            1.5 + random.nextDouble() * 2,
            shimmerPaint,
          );
        }
      }
    }

    // 涟漪效果
    for (final ripple in ripples) {
      for (int i = 0; i < 3; i++) {
        final rippleRadius = 10.0 + animValue * 40 + i * 15;
        final ripplePaint = Paint()
          ..color = InkColors.su.withValues(alpha: (0.15 - animValue * 0.15).clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawCircle(ripple, rippleRadius, ripplePaint);
      }
    }

    // 进度环（墨色深浅表示）
    final progressPaint = Paint()
      ..color = InkColors.dai.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: maxRadius + 15),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant InkPoolPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      animValue != oldDelegate.animValue ||
      ripples.length != oldDelegate.ripples.length;
}

/// 烟雾粒子绘制器 — 归零动效
class SmokePainter extends CustomPainter {
  final List<InkParticle> particles;

  SmokePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()
        ..color = InkColors.liujin.withValues(alpha: p.opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.radius * 0.5);
      canvas.drawCircle(p.position, p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SmokePainter oldDelegate) => true;
}
