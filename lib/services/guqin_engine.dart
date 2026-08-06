import 'dart:math';
import 'package:flutter_soloud/flutter_soloud.dart';

/// 古琴背景音乐引擎
/// 5 首中国传统古琴名曲，按收益类别匹配播放，每次从随机位置开始
class GuqinEngine {
  GuqinEngine._();
  static final GuqinEngine instance = GuqinEngine._();

  SoLoud get _soloud => SoLoud.instance;
  bool _initialized = false;

  /// 预加载的音频源
  final Map<String, AudioSource> _sources = {};

  /// 当前播放句柄
  SoundHandle? _currentHandle;

  /// 收益类别 → 古琴名曲
  static const _categoryToFile = {
    'bigWin': 'assets/audio/meihua_sannong.mp3',     // 梅花三弄
    'smallWin': 'assets/audio/liushui.mp3',           // 流水
    'flat': 'assets/audio/pingsha_luoyan.mp3',        // 平沙落雁
    'smallLoss': 'assets/audio/yangguan_sandie.mp3',  // 阳关三叠
    'bigLoss': 'assets/audio/puan_zhou.mp3',          // 普庵咒
  };

  /// P&L 百分比 → 收益类别
  static String _getCategoryId(double pnl) {
    if (pnl > 5) return 'bigWin';
    if (pnl > 0) return 'smallWin';
    if (pnl == 0) return 'flat';
    if (pnl > -10) return 'smallLoss';
    return 'bigLoss';
  }

  /// 初始化引擎并预加载全部 5 首 MP3（app 启动时调用）
  Future<void> init() async {
    if (_initialized) return;
    try {
      await _soloud.init();
      for (final entry in _categoryToFile.entries) {
        _sources[entry.key] = await _soloud.loadAsset(
          entry.value,
          mode: LoadMode.memory,
        );
      }
      _initialized = true;
    } catch (_) {
      // 音频可选，静默失败
    }
  }

  /// 根据 P&L 播放对应古琴曲，从随机位置开始，淡入
  Future<void> playForPnl(double pnl) async {
    if (!_initialized) return;
    await stop();

    final categoryId = _getCategoryId(pnl);
    final source = _sources[categoryId];
    if (source == null) return;

    try {
      final duration = _soloud.getLength(source);
      // 保留最后 60 秒不作为起始点，避免刚开始就快结束
      final safeEnd = duration - const Duration(seconds: 60);
      final randomStart = safeEnd.inMilliseconds > 0
          ? Duration(milliseconds: Random().nextInt(safeEnd.inMilliseconds))
          : Duration.zero;

      _currentHandle = await _soloud.play(source, volume: 0, looping: true);
      _soloud.seek(_currentHandle!, randomStart);
      // 2 秒淡入
      _soloud.fadeVolume(
        _currentHandle!, 0.8, const Duration(seconds: 2),
      );
    } catch (_) {}
  }

  /// 淡出（2 秒）后停止
  Future<void> fadeOutAndStop() async {
    final h = _currentHandle;
    if (h == null || !_initialized) return;
    _currentHandle = null;
    try {
      _soloud.fadeVolume(h, 0, const Duration(seconds: 2));
      await Future.delayed(const Duration(milliseconds: 2200));
      try { await _soloud.stop(h); } catch (_) {}
    } catch (_) {}
  }

  /// 立即停止
  Future<void> stop() async {
    final h = _currentHandle;
    _currentHandle = null;
    if (h == null || !_initialized) return;
    try { await _soloud.stop(h); } catch (_) {}
  }

  /// 完全关闭引擎
  void dispose() {
    stop();
    if (_initialized) {
      _soloud.deinit();
      _initialized = false;
      _sources.clear();
    }
  }
}
