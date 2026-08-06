import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/ink_colors.dart';
import '../../core/constants/ink_strings.dart' show S;
import '../../core/widgets/ink_painter.dart';
import '../../services/providers.dart';
import '../void_page/void_screen.dart';

/// P1: 入界 — 磨墨入定
/// 用户顺时针摩擦屏幕"磨墨"，墨色渐深，金粉闪烁
class GatewayScreen extends ConsumerStatefulWidget {
  const GatewayScreen({super.key});

  @override
  ConsumerState<GatewayScreen> createState() => _GatewayScreenState();
}

class _GatewayScreenState extends ConsumerState<GatewayScreen>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _bgFadeController;
  final List<Offset> _ripples = [];

  // 磨墨手势追踪
  Offset? _lastPosition;
  double _totalDistance = 0;
  double _progress = 0;
  bool _complete = false;

  static const double _targetDistance = 3000; // 需要滑动的总距离

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _bgFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _bgFadeController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_complete) return;

    final pos = details.localPosition;
    if (_lastPosition != null) {
      _totalDistance += (pos - _lastPosition!).distance;
    }
    _lastPosition = pos;

    setState(() {
      _progress = (_totalDistance / _targetDistance).clamp(0.0, 1.0);
      _ripples.add(pos);
      if (_ripples.length > 5) _ripples.removeAt(0);
    });

    ref.read(inkGrindProgressProvider.notifier).state = _progress;

    // 间歇触觉反馈
    if (_totalDistance % 200 < 5) {
      HapticFeedback.lightImpact();
    }

    if (_progress >= 1.0 && !_complete) {
      _onComplete();
    }
  }

  void _onComplete() {
    setState(() => _complete = true);
    HapticFeedback.heavyImpact();
    _bgFadeController.forward();

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const VoidScreen(),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: InkColors.xuan,
      body: Stack(
        children: [
          // 背景数字矩阵（随磨墨进度消失）
          if (!_complete)
            Opacity(
              opacity: (1.0 - _progress).clamp(0.0, 1.0),
              child: CustomPaint(
                painter: _BackgroundMatrixPainter(seed: 55),
                size: size,
              ),
            ),

          // 主体墨池区域
          Center(
            child: GestureDetector(
              onPanUpdate: _onPanUpdate,
              onPanEnd: (_) => _lastPosition = null,
              child: AnimatedBuilder(
                animation: _rippleController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: InkPoolPainter(
                      progress: _progress,
                      ripples: _ripples,
                      animValue: _rippleController.value,
                    ),
                    size: Size(size.width * 0.8, size.width * 0.8),
                  );
                },
              ),
            ),
          ),

          // 顶部标题
          Positioned(
            top: MediaQuery.of(context).padding.top + 20,
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (S.gatewayZh(context).isNotEmpty)
                  Text(
                    S.gatewayZh(context),
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          letterSpacing: 8,
                        ),
                  ),
                if (S.gatewayZh(context).isNotEmpty)
                  const SizedBox(height: 4),
                Text(
                  S.gatewayEn(context),
                  style: S.gatewayZh(context).isNotEmpty
                      ? Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: InkColors.su.withValues(alpha: 0.3),
                          )
                      : Theme.of(context).textTheme.headlineLarge?.copyWith(
                            letterSpacing: 8,
                          ),
                ),
              ],
            ),
          ),

          // 底部提示
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Text(
              _complete ? S.grindComplete(context) : S.grindInk(context),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _complete
                        ? InkColors.liujin.withValues(alpha: 0.8)
                        : InkColors.su.withValues(alpha: 0.3),
                    letterSpacing: 4,
                  ),
            ).animate(target: _complete ? 1 : 0).scale(
                  begin: const Offset(1.0, 1.0),
                  end: const Offset(1.1, 1.1),
                  duration: 500.ms,
                ),
          ),

          // 完成时的全屏墨染效果
          if (_complete)
            AnimatedBuilder(
              animation: _bgFadeController,
              builder: (context, _) {
                return Container(
                  color: InkColors.moNong.withValues(alpha: _bgFadeController.value),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// 背景数字矩阵（静态，表示交易数据残留）
class _BackgroundMatrixPainter extends CustomPainter {
  final int seed;
  _BackgroundMatrixPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(seed);
    final digits = '0123456789.+-';

    for (int i = 0; i < 60; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final char = digits[random.nextInt(digits.length)];
      final opacity = 0.05 + random.nextDouble() * 0.1;

      final tp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(char.codeUnitAt(0)),
          style: TextStyle(
            color: InkColors.su.withValues(alpha: opacity),
            fontSize: 10 + random.nextDouble() * 6,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
