import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/ink_colors.dart';
import '../../core/constants/ink_strings.dart' show S;
import '../../core/widgets/five_elements_painter.dart';
import '../../core/widgets/five_elements_selector.dart' show TrendLineSelector;
import '../../services/providers.dart';
import '../calming/calming_screen.dart';

/// 首页 — P&L 输入后进入四部曲
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  PnlCategory? _selectedElement;
  int _selectedMoodIndex = -1;

  void _enterJourney() {
    final pnl = _selectedElement?.representativePnl ?? 0.0;
    final moods = S.moods(context);
    final mood = _selectedMoodIndex >= 0 ? moods[_selectedMoodIndex] : '';

    ref.read(pnlProvider.notifier).update(pnl, mood: mood);
    ref.read(journeyStageProvider.notifier).state = 0;

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const CalmingScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quote = ref.watch(dailyQuoteProvider);

    return Scaffold(
      backgroundColor: InkColors.xuan,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // 标题
              Text(
                S.appName(context),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      letterSpacing: 12,
                    ),
              ),
              if (S.appNameSub(context).isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  S.appNameSub(context),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: InkColors.su.withValues(alpha: 0.4),
                        letterSpacing: 6,
                      ),
                ),
              ],

              const Spacer(),

              // 每日金句
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: InkColors.liujin.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                ),
                child: Text(
                  quote,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: InkColors.su.withValues(alpha: 0.6),
                        height: 2.0,
                      ),
                ),
              ),

              const Spacer(),

              // 五行盈亏选择
              Text(
                S.pnlLabel(context),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      letterSpacing: 4,
                    ),
              ),
              const SizedBox(height: 16),
              TrendLineSelector(
                selected: _selectedElement,
                onSelected: (element) {
                  setState(() => _selectedElement = element);
                },
              ),

              const SizedBox(height: 24),

              // 心境选择
              Text(
                S.currentMood(context),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      letterSpacing: 4,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: List.generate(S.moods(context).length, (index) {
                  final mood = S.moods(context)[index];
                  final isSelected = _selectedMoodIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMoodIndex = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected
                              ? InkColors.liujin
                              : InkColors.dai.withValues(alpha: 0.4),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        mood,
                        style: TextStyle(
                          color: isSelected
                              ? InkColors.liujin
                              : InkColors.su.withValues(alpha: 0.5),
                          fontSize: 13,
                          fontWeight: FontWeight.w200,
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const Spacer(),

              // 入界按钮
              GestureDetector(
                onTap: _enterJourney,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: InkColors.su.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    S.enterButton(context),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          letterSpacing: 16,
                          color: InkColors.su.withValues(alpha: 0.7),
                        ),
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
