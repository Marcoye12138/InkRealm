import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/ink_colors.dart';
import 'vertical_text.dart';

/// 层叠双语禅师消息组件
/// 固定高度（8个中文字高）
/// 动画序列：中文竖排打字机（右→左，上→下）完成后 → 英文一次叠加显示
class BilingualZenMessage extends StatefulWidget {
  final String textZh;
  final String textEn;

  const BilingualZenMessage({
    super.key,
    required this.textZh,
    required this.textEn,
  });

  @override
  State<BilingualZenMessage> createState() => _BilingualZenMessageState();
}

class _BilingualZenMessageState extends State<BilingualZenMessage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _zhController;
  bool _zhDone = false;

  // 中文字号与行间距决定固定高度
  static const double _zhFontSize = 18;
  static const double _zhCharSpacing = 4;
  static const int _charsPerColumn = 8;

  /// 固定内容高度：给足高度避免字体 metrics 导致的微量溢出
  static const double _fixedHeight = 200;

  @override
  void initState() {
    super.initState();

    // 中文打字机时长：80ms/字，夹在 1s~3.5s
    final zhLen = widget.textZh.characters.length;
    final durationMs = (zhLen * 80).clamp(1000, 3500);

    _zhController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: durationMs),
    );

    _zhController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _zhDone = true);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _zhController.forward();
    });
  }

  @override
  void dispose() {
    _zhController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _fixedHeight,
      child: AnimatedBuilder(
        animation: _zhController,
        builder: (context, _) {
          final zhChars = widget.textZh.characters.toList();
          final zhVisible = (zhChars.length * _zhController.value).floor();
          final visibleZh = zhChars.take(zhVisible).join();

          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Layer 0: 中文竖排背景（气韵层）— 打字机效果
              // OverflowBox 让 VerticalText 自由布局，Stack.clipBehavior 裁剪溢出
              if (visibleZh.isNotEmpty)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Opacity(
                    opacity: 0.07,
                    child: VerticalText(
                      text: visibleZh,
                      maxCharsPerColumn: _charsPerColumn,
                      style: const TextStyle(
                        color: InkColors.su,
                        fontSize: _zhFontSize,
                        fontWeight: FontWeight.w100,
                        height: 1.0,
                      ),
                      columnSpacing: 18,
                      charSpacing: _zhCharSpacing,
                    ),
                  ),
                ),

              // Layer 1: 英文横排前景 — 中文完成后一次显示
              if (_zhDone)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        widget.textEn,
                        style: TextStyle(
                          color: InkColors.su.withValues(alpha: 0.85),
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                          height: 1.6,
                          letterSpacing: 0.5,
                          fontFamily: 'Cormorant Garamond',
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms),
                ),
            ],
          );
        },
      ),
    );
  }
}
