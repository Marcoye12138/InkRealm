import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/ink_colors.dart';
import '../constants/ink_strings.dart' show S;
import 'five_elements_painter.dart';

/// 趋势线选择器 — 横向 5 条笔触曲线，点选即定盈亏
class TrendLineSelector extends StatefulWidget {
  final PnlCategory? selected;
  final ValueChanged<PnlCategory> onSelected;

  const TrendLineSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<TrendLineSelector> createState() => _TrendLineSelectorState();
}

class _TrendLineSelectorState extends State<TrendLineSelector>
    with SingleTickerProviderStateMixin {
  late AnimationController _growController;

  @override
  void initState() {
    super.initState();
    // 笔触生长动画 — 总时长覆盖所有错落延迟
    _growController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
  }

  @override
  void dispose() {
    _growController.dispose();
    super.dispose();
  }

  /// 每个图标的错落生长区间
  Animation<double> _staggeredGrow(int index) {
    // 5 个项，每个延迟 100ms，笔触生长 800ms
    final start = index * 0.08;           // 0, 0.08, 0.16, 0.24, 0.32
    final end = (start + 0.55).clamp(0.0, 1.0); // 每个占 55% 的总时长
    return Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _growController,
        curve: Interval(start, end, curve: Curves.easeOut),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isChinese = S.isChinese(context);

    return AnimatedBuilder(
      animation: _growController,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(PnlCategory.values.length, (index) {
            final category = PnlCategory.values[index];
            final isSelected = widget.selected == category;
            final growAnim = _staggeredGrow(index);

            return GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                widget.onSelected(category);
              },
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 墨点晕染背景
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      width: isSelected ? 80 : 0,
                      height: isSelected ? 80 : 0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isSelected
                            ? RadialGradient(
                                colors: [
                                  InkColors.su.withValues(alpha: 0.06),
                                  Colors.transparent,
                                ],
                              )
                            : null,
                      ),
                    ),
                    // 内容列
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 趋势线笔触
                        AnimatedScale(
                          scale: isSelected ? 1.05 : 1.0,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          child: CustomPaint(
                            painter: TrendLinePainter(
                              category: category,
                              growProgress: growAnim.value,
                              isSelected: isSelected,
                            ),
                            size: const Size(48, 72),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // 中文标签
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 500),
                          style: TextStyle(
                            fontFamily: 'Noto Serif SC',
                            fontSize: 13,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w400,
                            color: isSelected
                                ? (category.isWin
                                    ? InkColors.liujin
                                    : category.isLoss
                                        ? InkColors.su.withValues(alpha: 0.8)
                                        : InkColors.su)
                                : InkColors.su.withValues(alpha: 0.3),
                          ),
                          child: Text(
                            isChinese ? category.cnLabel : category.enLabel,
                          ),
                        ),
                        const SizedBox(height: 3),
                        // 英文副标签
                        AnimatedOpacity(
                          opacity: isSelected ? 0.6 : 0.0,
                          duration: const Duration(milliseconds: 500),
                          child: Text(
                            isChinese ? category.enLabel : category.cnLabel,
                            style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w300,
                              color: InkColors.su.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
