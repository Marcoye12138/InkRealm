import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/ink_colors.dart';
import '../../core/constants/ink_strings.dart' show S;

/// 开机动画："碎数成墨，落水归零"
/// 第一幕：数字矩阵喧嚣 → 第二幕：墨滴坠落击碎 → 第三幕：圆相与标题 → 第四幕：入界
class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _matrixController;
  late AnimationController _inkDropController;
  late AnimationController _ensoController;
  late AnimationController _textController;

  int _phase = 0; // 0=矩阵, 1=墨滴, 2=圆相, 3=入界

  @override
  void initState() {
    super.initState();

    // 第一幕：数字矩阵
    _matrixController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // 第二幕：墨滴坠落
    _inkDropController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    // 第三幕：圆相
    _ensoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // 第四幕：文字淡入
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    // 第一幕：数字矩阵
    setState(() => _phase = 0);
    _matrixController.forward();
    await Future.delayed(const Duration(milliseconds: 1200));

    // 第二幕：墨滴坠落 + 触觉反馈
    setState(() => _phase = 1);
    _inkDropController.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    HapticFeedback.heavyImpact(); // 墨滴撞击时的震动
    await Future.delayed(const Duration(milliseconds: 700));

    // 第三幕：圆相
    setState(() => _phase = 2);
    _ensoController.forward();
    await Future.delayed(const Duration(milliseconds: 1500));

    // 第四幕：文字与入界引导
    setState(() => _phase = 3);
    _textController.forward();
  }

  @override
  void dispose() {
    _matrixController.dispose();
    _inkDropController.dispose();
    _ensoController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: InkColors.xuan,
      body: GestureDetector(
        onTap: _phase == 3 ? widget.onComplete : null,
        child: Stack(
          children: [
            // 第一幕：数字矩阵
            if (_phase == 0)
              AnimatedBuilder(
                animation: _matrixController,
                builder: (context, _) => CustomPaint(
                  painter: _MatrixPainter(
                    progress: _matrixController.value,
                  ),
                  size: MediaQuery.of(context).size,
                ),
              ),

            // 第二幕：墨滴坠落击碎数字
            if (_phase == 1)
              AnimatedBuilder(
                animation: _inkDropController,
                builder: (context, _) => CustomPaint(
                  painter: _InkDropPainter(
                    progress: _inkDropController.value,
                  ),
                  size: MediaQuery.of(context).size,
                ),
              ),

            // 第三幕：圆相（Enso）
            if (_phase >= 2)
              Center(
                child: AnimatedBuilder(
                  animation: _ensoController,
                  builder: (context, _) => CustomPaint(
                    painter: _EnsoBrushPainter(
                      progress: _ensoController.value,
                    ),
                    size: const Size(220, 220),
                  ),
                ),
              ),

            // 第三幕+：标题文字
            if (_phase >= 2)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      S.appName(context),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 42,
                            letterSpacing: 12,
                          ),
                    )
                        .animate(delay: 800.ms)
                        .fadeIn(duration: 1000.ms)
                        .scale(begin: const Offset(0.8, 0.8)),
                    if (S.appNameSub(context).isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        S.appNameSub(context),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: InkColors.su.withValues(alpha: 0.5),
                              fontSize: 16,
                              letterSpacing: 6,
                            ),
                      )
                          .animate(delay: 1200.ms)
                          .fadeIn(duration: 800.ms),
                    ],
                  ],
                ),
              ),

            // 第四幕：Slogan 与入界提示
            if (_phase == 3)
              Positioned(
                bottom: 120,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Text(
                      S.slogan(context),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: InkColors.su.withValues(alpha: 0.4),
                            letterSpacing: 3,
                          ),
                    ).animate().fadeIn(duration: 1000.ms),
                    const SizedBox(height: 40),
                    // 金色光点
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: InkColors.liujin,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: InkColors.liujin.withValues(alpha: 0.5),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(
                          begin: const Offset(1.0, 1.0),
                          end: const Offset(1.3, 1.3),
                          duration: 1500.ms,
                        ),
                    const SizedBox(height: 16),
                    Text(
                      S.touchToEnter(context),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: InkColors.su.withValues(alpha: 0.3),
                            letterSpacing: 4,
                          ),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .fadeIn(duration: 1500.ms)
                        .then()
                        .fadeOut(duration: 1500.ms),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 第一幕：数字矩阵绘制器（模拟交易数据流）
class _MatrixPainter extends CustomPainter {
  final double progress;
  final Random _random = Random(12);

  _MatrixPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final chars = '01234567890.+-%%¥\$';
    final colors = [
      const Color(0xFFFF3B30), // 红
      const Color(0xFF34C759), // 绿
      InkColors.su,            // 白
    ];

    for (int i = 0; i < 120; i++) {
      final x = _random.nextDouble() * size.width;
      final y = _random.nextDouble() * size.height;
      final color = colors[_random.nextInt(3)];
      final char = chars[_random.nextInt(chars.length)];
      final opacity = (0.3 + _random.nextDouble() * 0.5) * (1.0 - progress * 0.5);

      final tp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(char.codeUnitAt(0)),
          style: TextStyle(
            color: color.withValues(alpha: opacity),
            fontSize: 10 + _random.nextDouble() * 8,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant _MatrixPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

/// 第二幕：墨滴坠落绘制器
class _InkDropPainter extends CustomPainter {
  final double progress;

  _InkDropPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    if (progress < 0.45) {
      // 墨滴下落
      final dropY = size.height * progress / 0.45 * 0.5;
      final dropPaint = Paint()
        ..color = InkColors.moNong
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(center.dx, dropY),
        8 + progress * 5,
        dropPaint,
      );
    } else {
      // 墨水冲击扩散
      final expandProgress = (progress - 0.45) / 0.55;
      final radius = expandProgress * size.width * 0.8;

      final inkPaint = Paint()
        ..color = InkColors.moNong.withValues(alpha: 1.0 - expandProgress * 0.3)
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, expandProgress * 30);

      canvas.drawCircle(center, radius, inkPaint);

      // 素色裂缝光芒
      if (expandProgress < 0.5) {
        final crackPaint = Paint()
          ..color = InkColors.su.withValues(alpha: 0.3 * (1.0 - expandProgress * 2))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;

        final random = Random(33);
        for (int i = 0; i < 12; i++) {
          final angle = random.nextDouble() * 2 * pi;
          final len = radius * 0.5 * random.nextDouble();
          canvas.drawLine(
            center,
            Offset(
              center.dx + cos(angle) * len,
              center.dy + sin(angle) * len,
            ),
            crackPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _InkDropPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

/// 第三幕：圆相笔触绘制器（带飞白效果）
class _EnsoBrushPainter extends CustomPainter {
  final double progress;

  _EnsoBrushPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // 绘制的角度范围（留30度缺口）
    final sweepAngle = progress * (2 * pi - pi / 6);

    final paint = Paint()
      ..color = InkColors.su.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // 主笔画
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepAngle,
      false,
      paint,
    );

    // 飞白效果（枯笔）— 在笔画末端减淡
    if (progress > 0.6) {
      final flyWhitePaint = Paint()
        ..color = InkColors.su.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      final startAngle = -pi / 2 + sweepAngle * 0.7;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius + 2),
        startAngle,
        sweepAngle * 0.25,
        false,
        flyWhitePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnsoBrushPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
