import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';

/// 水墨扩散式思考指示器
/// 三层墨圈同心扩散，替代简单的 _BreathingDot
class InkBreathingIndicator extends StatefulWidget {
  const InkBreathingIndicator({super.key});

  @override
  State<InkBreathingIndicator> createState() => _InkBreathingIndicatorState();
}

class _InkBreathingIndicatorState extends State<InkBreathingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _InkBreathingPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _InkBreathingPainter extends CustomPainter {
  final double progress;

  _InkBreathingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.4;

    // 三层扩散环，相位错开
    for (int i = 0; i < 3; i++) {
      final phase = (progress + i * 0.33) % 1.0;
      final radius = maxRadius * 0.2 + maxRadius * 0.8 * phase;
      final alpha = (1.0 - phase) * 0.4;

      final paint = Paint()
        ..color = InkColors.liujin.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * (1.0 - phase)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + phase * 4);

      canvas.drawCircle(center, radius, paint);
    }

    // 中心墨点
    final dotPaint = Paint()
      ..color = InkColors.liujin.withValues(
        alpha: 0.5 + sin(progress * 2 * pi) * 0.2,
      )
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    canvas.drawCircle(center, 3, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _InkBreathingPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
