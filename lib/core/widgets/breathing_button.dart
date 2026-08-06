import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';

/// 呼吸按钮 — 圆相(Enso)形态，若隐若现的涟漪动效
class BreathingButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final double size;

  const BreathingButton({
    super.key,
    required this.label,
    required this.onTap,
    this.size = 80,
  });

  @override
  State<BreathingButton> createState() => _BreathingButtonState();
}

class _BreathingButtonState extends State<BreathingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _EnsoPainter(
              progress: _controller.value,
              size: widget.size,
            ),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Center(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: InkColors.su.withValues(alpha: 0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w200,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EnsoPainter extends CustomPainter {
  final double progress;
  final double size;

  _EnsoPainter({required this.progress, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final center = Offset(canvasSize.width / 2, canvasSize.height / 2);
    final radius = size / 2;

    // 呼吸涟漪
    final breathScale = 0.95 + 0.05 * sin(progress * 2 * pi);
    final rippleOpacity = 0.2 + 0.1 * sin(progress * 2 * pi);

    // 外圈涟漪扩散
    final outerPaint = Paint()
      ..color = InkColors.dai.withValues(alpha: rippleOpacity * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawCircle(center, radius * (1.0 + progress * 0.15), outerPaint);

    // 圆相（未完全闭合的圆 — 禅宗Enso）
    final ensoPaint = Paint()
      ..color = InkColors.su.withValues(alpha: 0.3 + rippleOpacity * 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // 留一个缺口（约30度），模拟毛笔的圆相
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * breathScale),
      -pi * 0.15,
      pi * 1.85,
      false,
      ensoPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _EnsoPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
