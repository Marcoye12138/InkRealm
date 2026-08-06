import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';
import '../../models/art_params.dart';

/// 生成式水墨山水画绘制器
/// 根据 ArtParams 动态生成不同意境的山水
class InkLandscapePainter extends CustomPainter {
  final ArtParams params;
  final double animValue;

  InkLandscapePainter({required this.params, required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    _drawSky(canvas, size);
    _drawMountains(canvas, size);
    _drawFog(canvas, size);
    _drawWater(canvas, size);
    _drawMoon(canvas, size);
  }

  void _drawSky(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        InkColors.xuan,
        InkColors.dai.withValues(alpha: 0.5),
        InkColors.xuan.withValues(alpha: 0.8),
      ],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  void _drawMountains(Canvas canvas, Size size) {
    final random = Random(42);

    // 远山（淡墨）
    _drawMountainLayer(
      canvas, size,
      baseY: size.height * 0.35,
      maxHeight: size.height * 0.25 * params.ruggedness,
      color: InkColors.moDan.withValues(alpha: 0.3),
      segments: 8,
      random: random,
    );

    // 中山
    _drawMountainLayer(
      canvas, size,
      baseY: size.height * 0.45,
      maxHeight: size.height * 0.3 * params.ruggedness,
      color: InkColors.moQing.withValues(alpha: 0.5),
      segments: 6,
      random: random,
    );

    // 近山（浓墨）
    _drawMountainLayer(
      canvas, size,
      baseY: size.height * 0.55,
      maxHeight: size.height * 0.35 * params.ruggedness,
      color: InkColors.moNong.withValues(alpha: 0.7),
      segments: 5,
      random: random,
    );
  }

  void _drawMountainLayer(
    Canvas canvas,
    Size size, {
    required double baseY,
    required double maxHeight,
    required Color color,
    required int segments,
    required Random random,
  }) {
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, baseY);

    final segmentWidth = size.width / segments;
    for (int i = 0; i <= segments; i++) {
      final x = i * segmentWidth;
      final peakHeight = maxHeight * (0.3 + random.nextDouble() * 0.7);
      final y = baseY - peakHeight;

      if (i == 0) {
        path.lineTo(x, y);
      } else {
        final cpX = x - segmentWidth * 0.5;
        final cpY = y - maxHeight * 0.2 * random.nextDouble();
        path.quadraticBezierTo(cpX, cpY, x, y);
      }
    }

    path.lineTo(size.width, size.height);
    path.close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 墨水扩散模糊效果
    if (params.inkDiffusion > 0.5) {
      paint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        params.inkDiffusion * 4,
      );
    }

    canvas.drawPath(path, paint);
  }

  void _drawFog(Canvas canvas, Size size) {
    if (params.fogDensity < 0.1) return;

    final random = Random(77);
    final fogPaint = Paint()
      ..style = PaintingStyle.fill;

    for (int i = 0; i < (params.fogDensity * 8).toInt(); i++) {
      final cx = random.nextDouble() * size.width;
      final cy = size.height * 0.3 + random.nextDouble() * size.height * 0.3;
      final rx = 60.0 + random.nextDouble() * 120;
      final ry = 15.0 + random.nextDouble() * 25;

      // 云雾漂移动画
      final drift = sin(animValue * 2 * pi + i) * 20;

      fogPaint.color = InkColors.su.withValues(
        alpha: params.fogDensity * 0.15 * (0.5 + random.nextDouble() * 0.5),
      );
      fogPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + drift, cy),
          width: rx,
          height: ry,
        ),
        fogPaint,
      );
    }
  }

  void _drawWater(Canvas canvas, Size size) {
    final waterY = size.height * 0.65;

    // 水面渐变
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        InkColors.dai.withValues(alpha: 0.3),
        InkColors.xuan.withValues(alpha: 0.6),
      ],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, waterY, size.width, size.height - waterY),
      Paint()..shader = gradient.createShader(
        Rect.fromLTWH(0, waterY, size.width, size.height - waterY),
      ),
    );

    // 水波纹
    final wavePaint = Paint()
      ..color = InkColors.su.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (int i = 0; i < 5; i++) {
      final path = Path();
      final wy = waterY + 20 + i * 15.0;
      path.moveTo(0, wy);

      for (double x = 0; x <= size.width; x += 5) {
        final y = wy + sin(x * params.waveFrequency * 0.05 + animValue * 2 * pi + i) * 3;
        path.lineTo(x, y);
      }

      canvas.drawPath(path, wavePaint);
    }
  }

  void _drawMoon(Canvas canvas, Size size) {
    // 月亮（右上角）
    final moonCenter = Offset(size.width * 0.8, size.height * 0.12);
    final moonPaint = Paint()
      ..color = InkColors.su.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(moonCenter, 25, moonPaint);

    final moonCore = Paint()
      ..color = InkColors.su.withValues(alpha: 0.25);
    canvas.drawCircle(moonCenter, 15, moonCore);
  }

  @override
  bool shouldRepaint(covariant InkLandscapePainter oldDelegate) =>
      animValue != oldDelegate.animValue || params != oldDelegate.params;
}
