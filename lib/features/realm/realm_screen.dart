import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/ink_colors.dart';
import '../../core/constants/ink_strings.dart' show S;
import '../../core/widgets/ink_landscape_painter.dart';
import '../../models/art_params.dart';
import '../../services/providers.dart';
import '../whisper/whisper_screen.dart';

/// P2: 化境 — 山水盈亏图
/// 根据 P&L 数据生成动态水墨山水画
/// 亏损→深谷云雾，盈利→奇峰劲松，横盘→平湖秋月
class RealmScreen extends ConsumerStatefulWidget {
  const RealmScreen({super.key});

  @override
  ConsumerState<RealmScreen> createState() => _RealmScreenState();
}

class _RealmScreenState extends ConsumerState<RealmScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _fogCleared = false;
  bool _showPoem = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // 延迟显示诗句
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showPoem = true);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onLongPress() {
    if (!_fogCleared) {
      HapticFeedback.mediumImpact();
      setState(() => _fogCleared = true);
    }
  }

  void _navigateToWhisper() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const WhisperScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  String _getLandscapePoem() {
    final pnl = ref.read(pnlProvider);
    if (pnl.percentage > 5) return '奇峰突兀，劲松参天';
    if (pnl.percentage < -5) return '深谷云雾，万壑幽寂';
    return '平湖秋月，水天一色';
  }

  @override
  Widget build(BuildContext context) {
    final artParams = ref.watch(artParamsProvider);
    final pnl = ref.watch(pnlProvider);

    // 如果长按清除云雾，降低雾密度
    final displayParams = _fogCleared
        ? ArtParams(
            ruggedness: artParams.ruggedness,
            inkDiffusion: artParams.inkDiffusion,
            toneMode: artParams.toneMode,
            fogDensity: 0.05,
            waveFrequency: artParams.waveFrequency,
          )
        : artParams;

    return Scaffold(
      backgroundColor: InkColors.xuan,
      body: GestureDetector(
        onLongPress: _onLongPress,
        child: Stack(
          children: [
            // 动态山水画
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _animController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: InkLandscapePainter(
                      params: displayParams,
                      animValue: _animController.value,
                    ),
                  );
                },
              ),
            ),

            // 顶部标题
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  if (S.realmZh(context).isNotEmpty)
                    Text(
                      S.realmZh(context),
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            letterSpacing: 8,
                            color: InkColors.su.withValues(alpha: 0.7),
                          ),
                    ),
                  if (S.realmZh(context).isNotEmpty)
                    const SizedBox(height: 4),
                  Text(
                    S.realmEn(context),
                    style: S.realmZh(context).isNotEmpty
                        ? Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: InkColors.su.withValues(alpha: 0.25),
                            )
                        : Theme.of(context).textTheme.headlineLarge?.copyWith(
                              letterSpacing: 8,
                              color: InkColors.su.withValues(alpha: 0.7),
                            ),
                  ),
                ],
              ),
            ),

            // P&L 数值（模糊化显示，如隐于云雾）
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              right: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: InkColors.xuan.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${pnl.percentage >= 0 ? "+" : ""}${pnl.percentage.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: InkColors.su.withValues(alpha: 0.3),
                    fontSize: 14,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w200,
                  ),
                ),
              ),
            ),

            // 诗句（中央偏下）
            if (_showPoem)
              Positioned(
                bottom: 160,
                left: 40,
                right: 40,
                child: Text(
                  _getLandscapePoem(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: InkColors.su.withValues(alpha: 0.5),
                        letterSpacing: 6,
                        height: 2.5,
                      ),
                )
                    .animate()
                    .fadeIn(duration: 2000.ms)
                    .slideY(begin: 0.1, end: 0),
              ),

            // 长按提示
            if (!_fogCleared)
              Positioned(
                bottom: 120,
                left: 0,
                right: 0,
                child: Text(
                  S.longPressHint(context),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: InkColors.su.withValues(alpha: 0.25),
                        letterSpacing: 4,
                      ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .fadeIn(duration: 2000.ms)
                    .then()
                    .fadeOut(duration: 2000.ms),
              ),

            // 进入下一阶段 — 呼吸动效不二印章
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _navigateToWhisper,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 微型不二印章
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: InkColors.zhusha,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Center(
                          child: Text(
                            '不\n二',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.maShanZheng(
                              fontSize: 12,
                              color: InkColors.zhusha,
                              height: 1.1,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      )
                          .animate(
                            onPlay: (c) => c.repeat(reverse: true),
                          )
                          .scaleXY(
                            begin: 1.0,
                            end: 1.08,
                            duration: 2500.ms,
                            curve: Curves.easeInOut,
                          )
                          .fade(
                            begin: 0.7,
                            end: 1.0,
                            duration: 2500.ms,
                            curve: Curves.easeInOut,
                          ),
                      const SizedBox(height: 6),
                      // 副标题
                      Text(
                        S.isChinese(context) ? '入界问心' : 'Consult the Origin',
                        style: S.isChinese(context)
                            ? TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w200,
                                color: InkColors.su.withValues(alpha: 0.35),
                                letterSpacing: 4,
                              )
                            : GoogleFonts.cormorantGaramond(
                                fontSize: 10,
                                fontWeight: FontWeight.w300,
                                fontStyle: FontStyle.italic,
                                color: InkColors.su.withValues(alpha: 0.35),
                                letterSpacing: 2,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
