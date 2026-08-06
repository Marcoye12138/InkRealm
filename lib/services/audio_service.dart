import 'dart:math';
import '../models/art_params.dart';

/// 五音古琴动态音频系统
/// 基于 P&L 波动率的动态古琴音频参数生成
///
/// 五音映射:
/// - 宫(0) = 沉稳 (C, 安抚恐惧)
/// - 商(1) = 悲凉 (D)
/// - 角(2) = 舒展 (E, 默认平静)
/// - 徵(3) = 明亮 (G)
/// - 羽(4) = 清冷 (A, 对冲亢奋)
class AudioService {
  static const List<String> toneNames = ['宫', '商', '角', '徵', '羽'];
  static const List<int> midiRoots = [60, 62, 64, 67, 69]; // C D E G A

  /// 根据 ArtParams 生成音频参数
  static AudioParams generateParams(ArtParams artParams) {
    final toneMode = artParams.toneMode.clamp(0, 4);

    return AudioParams(
      toneMode: toneMode,
      toneName: toneNames[toneMode],
      rootNote: midiRoots[toneMode],
      bpm: _calculateBpm(artParams),
      velocity: _calculateVelocity(artParams),
      reverbLevel: artParams.fogDensity * 0.8,
      noteSequence: _generatePentatonicSequence(toneMode, artParams),
    );
  }

  /// BPM 保持在 60-72 之间
  static int _calculateBpm(ArtParams params) {
    // 波动大 → BPM低(更沉静); 平稳 → BPM中等
    final base = 66;
    final adjustment = (params.ruggedness * 12).toInt() - 6;
    return (base - adjustment).clamp(60, 72);
  }

  /// 弹拨力度 — 由 P&L 曲线二阶导数决定
  static double _calculateVelocity(ArtParams params) {
    // 险峻度高(大波动) → 中等力度; 平稳 → 轻柔
    return (0.3 + params.ruggedness * 0.4).clamp(0.2, 0.8);
  }

  /// 生成五声音阶序列
  static List<int> _generatePentatonicSequence(int toneMode, ArtParams params) {
    final random = Random(DateTime.now().day);
    final root = midiRoots[toneMode];

    // 五声音阶间隔: 宫(0) 商(2) 角(4) 徵(7) 羽(9)
    const intervals = [0, 2, 4, 7, 9];
    final notes = <int>[];

    // 根据险峻度决定音域范围
    final octaveRange = params.ruggedness > 0.6 ? 2 : 1;

    for (int i = 0; i < 16; i++) {
      final octave = random.nextInt(octaveRange + 1) - 1;
      final interval = intervals[random.nextInt(intervals.length)];
      notes.add(root + interval + octave * 12);
    }

    return notes;
  }
}

/// 音频参数
class AudioParams {
  final int toneMode;
  final String toneName;
  final int rootNote;
  final int bpm;
  final double velocity;
  final double reverbLevel;
  final List<int> noteSequence;

  const AudioParams({
    required this.toneMode,
    required this.toneName,
    required this.rootNote,
    required this.bpm,
    required this.velocity,
    required this.reverbLevel,
    required this.noteSequence,
  });
}
