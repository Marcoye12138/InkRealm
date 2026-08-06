/// 盈亏数据模型
class PnlData {
  final double percentage;
  final String mood;
  final DateTime date;

  const PnlData({
    required this.percentage,
    required this.mood,
    required this.date,
  });

  /// P&L 状态分类
  PnlState get state {
    if (percentage > 5) return PnlState.euphoric;
    if (percentage > 0) return PnlState.positive;
    if (percentage > -5) return PnlState.neutral;
    if (percentage > -10) return PnlState.negative;
    return PnlState.fearful;
  }

  factory PnlData.fromJson(Map<String, dynamic> json) {
    return PnlData(
      percentage: (json['percentage'] as num).toDouble(),
      mood: json['mood'] as String? ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'percentage': percentage,
        'mood': mood,
        'date': date.toIso8601String(),
      };
}

enum PnlState {
  euphoric,  // > +5% 极度亢奋/贪婪
  positive,  // 0% ~ +5%
  neutral,   // -5% ~ 0% 震荡
  negative,  // -10% ~ -5%
  fearful,   // < -10% 极度恐惧
}
