import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';

/// 竖排书法文字组件
/// 字符串拆分为单字 → 每列 maxCharsPerColumn 个字 → 列从右到左排布
class VerticalText extends StatelessWidget {
  final String text;
  final int maxCharsPerColumn;
  final TextStyle? style;
  final double columnSpacing;
  final double charSpacing;

  const VerticalText({
    super.key,
    required this.text,
    this.maxCharsPerColumn = 12,
    this.style,
    this.columnSpacing = 24,
    this.charSpacing = 8,
  });

  /// 中文标点符号集合（不应单独起列）
  static const _punctuation = {
    '，', '。', '、', '；', '：', '？', '！',
    '\u201C', '\u201D', '\u2018', '\u2019', '（', '）',
    '—', '…', '·', '～',
  };

  @override
  Widget build(BuildContext context) {
    final defaultStyle = TextStyle(
      color: InkColors.liujin.withValues(alpha: 0.85),
      fontSize: 18,
      fontWeight: FontWeight.w200,
      height: 1.0,
    );

    final effectiveStyle = defaultStyle.merge(style);
    final chars = text.characters.toList();
    final columns = <List<String>>[];

    // 分列：每列 maxCharsPerColumn 个字，标点跟随前字不单独起列
    List<String> currentCol = [];
    for (int i = 0; i < chars.length; i++) {
      final char = chars[i];

      if (currentCol.length >= maxCharsPerColumn) {
        // 检查下一个字符是否为标点，如果是则附加到当前列
        if (i < chars.length && _punctuation.contains(char)) {
          currentCol.add(char);
          columns.add(currentCol);
          currentCol = [];
          continue;
        }
        columns.add(currentCol);
        currentCol = [];
      }

      currentCol.add(char);
    }
    if (currentCol.isNotEmpty) {
      columns.add(currentCol);
    }

    // 列从右到左排布
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: columns.reversed.map((col) {
        return Padding(
          padding: EdgeInsets.only(left: columns.last == col ? 0 : columnSpacing),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int j = 0; j < col.length; j++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: j < col.length - 1 ? charSpacing : 0,
                  ),
                  child: Text(
                    col[j],
                    style: effectiveStyle,
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
