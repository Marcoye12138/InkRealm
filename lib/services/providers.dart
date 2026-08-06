import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pnl_data.dart';
import '../models/art_params.dart';
import '../models/zen_message.dart';
import 'api_service.dart';
import 'zen_corpus.dart';

/// 当前语言环境
final localeProvider = StateProvider<Locale>((ref) => const Locale('zh'));

/// API 服务单例
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// 当前 P&L 数据
final pnlProvider = StateNotifierProvider<PnlNotifier, PnlData>((ref) {
  return PnlNotifier();
});

class PnlNotifier extends StateNotifier<PnlData> {
  PnlNotifier()
      : super(PnlData(
          percentage: 0,
          mood: '',
          date: DateTime.now(),
        ));

  void update(double percentage, {String mood = ''}) {
    state = PnlData(
      percentage: percentage,
      mood: mood,
      date: DateTime.now(),
    );
  }
}

/// 艺术渲染参数（从 P&L 实时计算）
final artParamsProvider = Provider<ArtParams>((ref) {
  final pnl = ref.watch(pnlProvider);
  return ArtParams.fromPnl(pnl.percentage);
});

/// 禅师会话状态
class ZenSession {
  final String? sessionId;
  final int turnCount;
  final int maxTurns;
  final bool isExhausted;

  const ZenSession({
    this.sessionId,
    this.turnCount = 0,
    this.maxTurns = 10,
    this.isExhausted = false,
  });

  ZenSession copyWith({
    String? sessionId,
    int? turnCount,
    int? maxTurns,
    bool? isExhausted,
  }) {
    return ZenSession(
      sessionId: sessionId ?? this.sessionId,
      turnCount: turnCount ?? this.turnCount,
      maxTurns: maxTurns ?? this.maxTurns,
      isExhausted: isExhausted ?? this.isExhausted,
    );
  }

  int get remaining => maxTurns - turnCount;
}

final zenSessionProvider =
    StateNotifierProvider<ZenSessionNotifier, ZenSession>((ref) {
  return ZenSessionNotifier();
});

class ZenSessionNotifier extends StateNotifier<ZenSession> {
  ZenSessionNotifier() : super(const ZenSession());

  void update({String? sessionId, int? turnCount, int? maxTurns}) {
    state = state.copyWith(
      sessionId: sessionId,
      turnCount: turnCount,
      maxTurns: maxTurns,
    );
  }

  void markExhausted() {
    state = state.copyWith(isExhausted: true);
  }

  void reset() {
    state = const ZenSession();
  }
}

/// 禅师对话消息列表
final zenMessagesProvider =
    StateNotifierProvider<ZenMessagesNotifier, List<ZenMessage>>((ref) {
  return ZenMessagesNotifier(ref);
});

class ZenMessagesNotifier extends StateNotifier<List<ZenMessage>> {
  final Ref _ref;

  ZenMessagesNotifier(this._ref) : super([]);

  Future<void> sendMessage(String content) async {
    // 添加用户消息
    state = [
      ...state,
      ZenMessage(content: content, isUser: true, timestamp: DateTime.now()),
    ];

    final pnl = _ref.read(pnlProvider);
    final api = _ref.read(apiServiceProvider);
    final session = _ref.read(zenSessionProvider);

    // 尝试后端（Gemini / corpus fallback）
    final replyMap = await api.zenChat(
      message: content,
      pnl: pnl.percentage,
      mood: pnl.mood,
      sessionId: session.sessionId,
    );

    // 处理后端响应
    if (replyMap != null) {
      // 对话耗尽
      if (replyMap['exhausted'] == 'true') {
        _ref.read(zenSessionProvider.notifier).markExhausted();
        return;
      }

      // 正常 Gemini / corpus 响应
      final sessionId = replyMap['sessionId'] ?? '';
      final turnCount = int.tryParse(replyMap['turnCount'] ?? '') ?? 0;
      final maxTurns = int.tryParse(replyMap['maxTurns'] ?? '') ?? 10;
      final mode = replyMap['mode'] ?? 'corpus';

      _ref.read(zenSessionProvider.notifier).update(
            sessionId: sessionId,
            turnCount: turnCount,
            maxTurns: maxTurns,
          );

      state = [
        ...state,
        ZenMessage(
          content: replyMap['original_cn'] ?? '',
          contentEn: replyMap['poetic_en'] ?? '',
          source: replyMap['source'] ?? '',
          isUser: false,
          timestamp: DateTime.now(),
          turnCount: turnCount,
          maxTurns: maxTurns,
          mode: mode,
        ),
      ];
    } else {
      // 网络不可达 — 本地语料库降级
      final bilingual = ZenCorpus.getResponse(content, pnl.percentage);
      state = [
        ...state,
        ZenMessage(
          content: bilingual.zh,
          contentEn: bilingual.en,
          source: bilingual.source,
          isUser: false,
          timestamp: DateTime.now(),
          mode: 'local',
        ),
      ];
    }
  }

  void clear() => state = [];

  void setInitial(List<ZenMessage> messages) => state = messages;
}

/// 每日金句
final dailyQuoteProvider = Provider<String>((ref) {
  final pnl = ref.watch(pnlProvider);
  return ZenCorpus.getQuote(pnl.state);
});

/// 归零语录
final resetQuoteProvider = Provider<String>((ref) {
  return ZenCorpus.resetQuotes[DateTime.now().day % ZenCorpus.resetQuotes.length];
});

/// 四部曲进度 (0: 入界, 1: 化境, 2: 墨语, 3: 归零)
final journeyStageProvider = StateProvider<int>((ref) => 0);

/// 磨墨进度 0.0 ~ 1.0
final inkGrindProgressProvider = StateProvider<double>((ref) => 0.0);
