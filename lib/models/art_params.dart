/// P&L 转换为艺术渲染参数
class ArtParams {
  /// 山水险峻度 0.0 (平湖) ~ 1.0 (险峰)
  final double ruggedness;

  /// 墨水扩散系数 0.0 (焦墨) ~ 1.0 (淡墨)
  final double inkDiffusion;

  /// 古琴音调 (宫0/商1/角2/徵3/羽4)
  final int toneMode;

  /// 云雾密度 0.0 ~ 1.0
  final double fogDensity;

  /// 水波频率
  final double waveFrequency;

  const ArtParams({
    required this.ruggedness,
    required this.inkDiffusion,
    required this.toneMode,
    required this.fogDensity,
    required this.waveFrequency,
  });

  factory ArtParams.fromPnl(double pnlPercentage) {
    final absP = pnlPercentage.abs();
    if (pnlPercentage > 5) {
      // 大盈：奇峰劲松
      return ArtParams(
        ruggedness: (absP / 20).clamp(0.6, 1.0),
        inkDiffusion: 0.3,
        toneMode: 4, // 羽调 — 清冷
        fogDensity: 0.2,
        waveFrequency: 0.3,
      );
    } else if (pnlPercentage < -5) {
      // 大亏：深谷云雾
      return ArtParams(
        ruggedness: (absP / 20).clamp(0.4, 0.8),
        inkDiffusion: 0.8,
        toneMode: 0, // 宫调 — 沉稳
        fogDensity: (absP / 15).clamp(0.5, 0.9),
        waveFrequency: 0.1,
      );
    } else {
      // 横盘：平湖秋月
      return ArtParams(
        ruggedness: 0.2,
        inkDiffusion: 0.6,
        toneMode: 2, // 角调 — 舒展
        fogDensity: 0.3,
        waveFrequency: 0.5,
      );
    }
  }

  factory ArtParams.fromJson(Map<String, dynamic> json) {
    return ArtParams(
      ruggedness: (json['ruggedness'] as num).toDouble(),
      inkDiffusion: (json['inkDiffusion'] as num).toDouble(),
      toneMode: json['toneMode'] as int,
      fogDensity: (json['fogDensity'] as num).toDouble(),
      waveFrequency: (json['waveFrequency'] as num).toDouble(),
    );
  }
}
