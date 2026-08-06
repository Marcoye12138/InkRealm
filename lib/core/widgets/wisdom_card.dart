import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/ink_colors.dart';

/// BuerResponseCard — msg.html 风格：
/// 玻璃模糊卡片 + 竖排残影 + 朱砂印章 + 金线底栏
class BuerResponseCard extends StatelessWidget {
  final String poeticEn;
  final String originalCn;
  final String source;
  final bool isChinese;

  const BuerResponseCard({
    super.key,
    required this.poeticEn,
    required this.originalCn,
    this.source = '',
    this.isChinese = false,
  });

  @override
  Widget build(BuildContext context) {
    // 残影文字：去除标点
    final ghostText =
        originalCn.replaceAll(RegExp(r'[，。、；：！？""''《》（）]'), '');

    // 竖排文字：每列 3 字，从右到左
    const int charsPerCol = 3;
    final ghostChars = ghostText.characters.take(12).toList();
    final List<List<String>> columns = [];
    for (int i = 0; i < ghostChars.length; i += charsPerCol) {
      columns.add(ghostChars.sublist(
          i, i + charsPerCol > ghostChars.length ? ghostChars.length : i + charsPerCol));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 50),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            decoration: BoxDecoration(
              color: const Color(0x0AF2F0E9), // ~4% su
              border: Border.all(
                color: InkColors.liujin.withValues(alpha: 0.15),
                width: 0.5,
              ),
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 40,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(25, 30, 25, 20),
            child: Stack(
              children: [
                // 竖排残影 — 卡片内右侧，从右到左排列
                Positioned(
                  right: 0,
                  top: -10,
                  child: IgnorePointer(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: columns.reversed.map((col) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: col.map((char) {
                              return Text(
                                char,
                                style: TextStyle(
                                  fontFamily: 'ShouJin',
                                  fontSize: 36,
                                  height: 1.25,
                                  letterSpacing: 0,
                                  color: Color(isChinese ? 0x59F2F0E9 : 0x14F2F0E9), // 35% / 8%
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 1200.ms, delay: 400.ms),

                // 主内容
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 中文模式：显示原文；英文模式：显示英文诗意意译
                    if (!isChinese)
                      Padding(
                        padding: EdgeInsets.only(
                          right: columns.length * 38.0,
                        ),
                        child: Text(
                          poeticEn,
                          style: const TextStyle(
                            fontFamily: 'Cormorant Garamond',
                            fontWeight: FontWeight.w300,
                            fontStyle: FontStyle.italic,
                            fontSize: 21,
                            height: 1.5,
                            color: Color(0xFFF2F0E9),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 900.ms, delay: 300.ms)
                          .slideY(
                              begin: 0.06,
                              end: 0,
                              duration: 900.ms,
                              delay: 300.ms),
                    if (isChinese)
                      Padding(
                        padding: EdgeInsets.only(
                          right: columns.length * 38.0,
                        ),
                        child: Text(
                          originalCn,
                          style: const TextStyle(
                            fontFamily: 'Noto Serif SC',
                            fontWeight: FontWeight.w300,
                            fontSize: 18,
                            height: 1.8,
                            color: Color(0xFFF2F0E9),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 900.ms, delay: 300.ms)
                          .slideY(
                              begin: 0.06,
                              end: 0,
                              duration: 900.ms,
                              delay: 300.ms),

                    const SizedBox(height: 25),

                    // 底栏：金色分割线 + 出处（左）+ 印章（右）
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: InkColors.liujin.withValues(alpha: 0.2),
                            width: 0.5,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.only(top: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // 出处
                          if (source.isNotEmpty)
                            Flexible(
                              child: Text(
                                source.toUpperCase(),
                                style: TextStyle(
                                  fontFamily: 'Noto Serif SC',
                                  fontWeight: FontWeight.w200,
                                  fontSize: 9.5,
                                  letterSpacing: 3,
                                  color: InkColors.dai,
                                ),
                              ),
                            ),

                          // 朱砂印章（微旋转）
                          Transform.rotate(
                            angle: -4 * pi / 180,
                            child: _SealStamp(),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms, delay: 700.ms),
                  ],
                ),
              ],
            ),
          ),
        ),
      )
          .animate()
          .fadeIn(duration: 700.ms)
          .slideY(begin: 0.08, end: 0, duration: 700.ms),
    );
  }
}

/// 朱砂印章 "不二"
class _SealStamp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(32, 32),
      painter: _SealStampPainter(),
    );
  }
}

class _SealStampPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final vermilion = InkColors.zhusha;
    final rng = Random(42);

    // Border
    final borderPaint = Paint()
      ..color = vermilion.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawRect(rect, borderPaint);

    // Characters
    final textPainter = TextPainter(
      text: TextSpan(
        text: '不\n二',
        style: TextStyle(
          fontFamily: 'Noto Serif SC',
          fontWeight: FontWeight.w900,
          fontSize: 11,
          color: vermilion.withValues(alpha: 0.8),
          height: 1.15,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout(maxWidth: size.width);
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );

    // Ink spatters
    for (int i = 0; i < 4; i++) {
      final spatterPaint = Paint()
        ..color = vermilion.withValues(alpha: rng.nextDouble() * 0.06)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        rng.nextDouble() * 1.0 + 0.2,
        spatterPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SealStampPainter oldDelegate) => false;
}
