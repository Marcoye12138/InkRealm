import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;

/// 静心模式数据（选中的一组）
class CalmingMode {
  final String title;
  final String subtitle;
  final String text;
  final String source;
  final String curveStyle;
  final CalmingMusicParams music;

  const CalmingMode({
    required this.title,
    required this.subtitle,
    required this.text,
    required this.source,
    required this.curveStyle,
    required this.music,
  });

  factory CalmingMode.fromJson(Map<String, dynamic> json) {
    return CalmingMode(
      title: json['title'] as String,
      subtitle: (json['subtitle'] ?? json['sub']) as String,
      text: json['text'] as String,
      source: json['source'] as String,
      curveStyle: json['curveStyle'] as String? ?? '',
      music: CalmingMusicParams.fromJson(json['music'] as Map<String, dynamic>),
    );
  }
}

/// 音乐参数
class CalmingMusicParams {
  final double baseOctave;
  final int tempo;
  final double reverbMix;
  final List<double> droneFreqs;
  final double masterVol;
  final String mood;

  const CalmingMusicParams({
    required this.baseOctave,
    required this.tempo,
    required this.reverbMix,
    required this.droneFreqs,
    required this.masterVol,
    this.mood = '',
  });

  factory CalmingMusicParams.fromJson(Map<String, dynamic> json) {
    return CalmingMusicParams(
      baseOctave: (json['baseOctave'] as num).toDouble(),
      tempo: (json['tempo'] as num).toInt(),
      reverbMix: (json['reverbMix'] as num).toDouble(),
      droneFreqs: (json['droneFreqs'] as List).map((e) => (e as num).toDouble()).toList(),
      masterVol: (json['masterVol'] as num).toDouble(),
      mood: (json['mood'] ?? json['key'] ?? '') as String,
    );
  }
}

/// 静心数据管理 — 从 calm.json 加载 5 类 × 10 组资源，随机选取
class CalmingData {
  CalmingData._();

  static final _random = Random();
  static Map<String, dynamic>? _cachedData;

  /// calm.json 的 curveShape → 内部曲线风格名
  static const _curveShapeMap = {
    'strong_rally_with_pullback': 'rise_then_fall',
    'gentle_uptrend': 'gentle_rise',
    'sideways_oscillation': 'stillness',
    'gentle_downtrend_with_bounces': 'dip_recover',
    'sharp_decline_with_hope': 'deep_valley',
  };

  /// 根据 P&L 百分比确定类别 id
  static String _getCategoryId(double pnl) {
    if (pnl > 5) return 'bigWin';
    if (pnl > 0) return 'smallWin';
    if (pnl == 0) return 'flat';
    if (pnl > -10) return 'smallLoss';
    return 'bigLoss';
  }

  /// 从 calm.json 资源文件加载并随机选取一组
  static Future<CalmingMode?> loadRandomMode(double pnl) async {
    try {
      _cachedData ??= jsonDecode(
        await rootBundle.loadString('assets/data/calm.json'),
      ) as Map<String, dynamic>;

      final categoryId = _getCategoryId(pnl);
      final categories = _cachedData!['categories'] as List;
      final category = categories.firstWhere(
        (c) => (c as Map<String, dynamic>)['id'] == categoryId,
      ) as Map<String, dynamic>;

      final sets = category['sets'] as List;
      final randomSet = sets[_random.nextInt(sets.length)] as Map<String, dynamic>;
      final curveShape = category['curveShape'] as String;

      return CalmingMode(
        title: randomSet['title'] as String,
        subtitle: randomSet['sub'] as String,
        text: randomSet['text'] as String,
        source: randomSet['source'] as String,
        curveStyle: _curveShapeMap[curveShape] ?? 'stillness',
        music: CalmingMusicParams.fromJson(
          randomSet['music'] as Map<String, dynamic>,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// 同步 fallback — 每类 1 条硬编码数据（asset 加载前 / 失败时使用）
  static CalmingMode getModeForPnl(double pnl) {
    if (pnl > 5) return _bigWin;
    if (pnl > 0) return _smallWin;
    if (pnl == 0) return _flat;
    if (pnl > -10) return _smallLoss;
    return _bigLoss;
  }

  static const _bigWin = CalmingMode(
    title: '功遂身退',
    subtitle: '盈满则亏 · 知止不殆',
    text: '持而盈之不如其已揣而锐之不可长保金玉满堂莫之能守富贵而骄自遗其咎功遂身退天之道也',
    source: '《道德经》第九章 · 老子',
    curveStyle: 'rise_then_fall',
    music: CalmingMusicParams(baseOctave: 1, tempo: 550, reverbMix: 0.25, droneFreqs: [130.81, 196.00], masterVol: 0.5, mood: 'bright_grounding'),
  );

  static const _smallWin = CalmingMode(
    title: '知足常乐',
    subtitle: '不盈不亏 · 心安即福',
    text: '知者不言言者不知塞其兑闭其门挫其锐解其纷和其光同其尘是谓玄同',
    source: '《道德经》第五十六章 · 老子',
    curveStyle: 'gentle_rise',
    music: CalmingMusicParams(baseOctave: 0.5, tempo: 620, reverbMix: 0.3, droneFreqs: [98.00, 146.83], masterVol: 0.5, mood: 'gentle_content'),
  );

  static const _flat = CalmingMode(
    title: '守静归真',
    subtitle: '无得无失 · 万物归根',
    text: '致虚极守静笃万物并作吾以观复夫物芸芸各复归其根归根曰静静曰复命复命曰常知常曰明',
    source: '《道德经》第十六章 · 老子',
    curveStyle: 'stillness',
    music: CalmingMusicParams(baseOctave: 0, tempo: 720, reverbMix: 0.4, droneFreqs: [65.41, 98.00], masterVol: 0.45, mood: 'still_deep'),
  );

  static const _smallLoss = CalmingMode(
    title: '曲则全',
    subtitle: '少则得 · 枉则直',
    text: '曲则全枉则直洼则盈敝则新少则得多则惑是以圣人抱一为天下式',
    source: '《道德经》第二十二章 · 老子',
    curveStyle: 'dip_recover',
    music: CalmingMusicParams(baseOctave: 0, tempo: 680, reverbMix: 0.35, droneFreqs: [73.42, 110.00], masterVol: 0.5, mood: 'warm_reassuring'),
  );

  static const _bigLoss = CalmingMode(
    title: '上善若水',
    subtitle: '水善利万物而不争 · 处众人之所恶',
    text: '上善若水水善利万物而不争处众人之所恶故几于道居善地心善渊与善仁言善信正善治事善能动善时夫唯不争故无尤',
    source: '《道德经》第八章 · 老子',
    curveStyle: 'deep_valley',
    music: CalmingMusicParams(baseOctave: -0.5, tempo: 820, reverbMix: 0.5, droneFreqs: [55.00, 82.41], masterVol: 0.55, mood: 'deep_embracing'),
  );

  /// 生成曲线数据，翻译自 afterbell.html 的 curveGen 函数
  static List<double> generateCurve(String curveStyle, int length) {
    final rng = Random();
    switch (curveStyle) {
      case 'rise_then_fall':
        return _riseThenFall(length, rng);
      case 'gentle_rise':
        return _gentleRise(length, rng);
      case 'stillness':
        return _stillness(length, rng);
      case 'dip_recover':
        return _dipRecover(length, rng);
      case 'deep_valley':
        return _deepValley(length, rng);
      default:
        return _stillness(length, rng);
    }
  }

  // bigWin: 先涨后回落
  static List<double> _riseThenFall(int n, Random rng) {
    final d = <double>[];
    for (int i = 0; i < n; i++) {
      final t = i / n;
      final p = 30 +
          t * 38 +
          sin(t * pi * 0.8) * 8 +
          sin(t * pi * 3.5 + 1) * 3 +
          cos(t * pi * 7) * 1.5 +
          (rng.nextDouble() - 0.5) * 1.2 -
          (t > 0.85 ? (t - 0.85) * 60 : 0);
      d.add(p);
    }
    return d;
  }

  // smallWin: 温和上行
  static List<double> _gentleRise(int n, Random rng) {
    final d = <double>[];
    for (int i = 0; i < n; i++) {
      final t = i / n;
      final p = 45 +
          t * 12 +
          sin(t * pi * 1.2) * 5 +
          sin(t * pi * 4 + 0.8) * 2.5 +
          cos(t * pi * 8) * 1 +
          (rng.nextDouble() - 0.5) * 1;
      d.add(p);
    }
    return d;
  }

  // flat: 平静波动
  static List<double> _stillness(int n, Random rng) {
    final d = <double>[];
    for (int i = 0; i < n; i++) {
      final t = i / n;
      final p = 50 +
          sin(t * pi * 2.5) * 4 +
          sin(t * pi * 5.5 + 1.5) * 2.5 +
          cos(t * pi * 9 + 0.5) * 1.2 +
          (rng.nextDouble() - 0.5) * 1;
      d.add(p);
    }
    return d;
  }

  // smallLoss: 下行带波动
  static List<double> _dipRecover(int n, Random rng) {
    final d = <double>[];
    for (int i = 0; i < n; i++) {
      final t = i / n;
      final p = 55 -
          t * 11 +
          sin(t * pi * 1.5) * 6 +
          sin(t * pi * 4.5 + 2) * 2 +
          cos(t * pi * 8) * 1.2 +
          (rng.nextDouble() - 0.5) * 1;
      d.add(p);
    }
    return d;
  }

  // bigLoss: 深V走势（崩盘→反弹→再跌→希望）
  static List<double> _deepValley(int n, Random rng) {
    final d = <double>[];
    for (int i = 0; i < n; i++) {
      final t = i / n;
      final crash = -t * 30;
      final bounce = (t > 0.3 && t < 0.45)
          ? sin((t - 0.3) / 0.15 * pi) * 8
          : 0.0;
      final cap = (t > 0.55 && t < 0.7)
          ? -6 * sin((t - 0.55) / 0.15 * pi)
          : 0.0;
      final hope = t > 0.85 ? (t - 0.85) * 35 : 0.0;
      final p = 65 +
          crash +
          bounce +
          cap +
          hope +
          sin(t * pi * 5) * 2 +
          (rng.nextDouble() - 0.5) * 1.2;
      d.add(p);
    }
    return d;
  }
}
