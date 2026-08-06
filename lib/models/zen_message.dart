/// 禅师对话消息
class ZenMessage {
  final String content;
  final String? contentEn;
  final String? source;
  final String? interpretation;
  final bool isUser;
  final DateTime timestamp;
  final int? turnCount;
  final int? maxTurns;
  final String? mode; // 'gemini' | 'corpus' | null

  const ZenMessage({
    required this.content,
    this.contentEn,
    this.source,
    this.interpretation,
    required this.isUser,
    required this.timestamp,
    this.turnCount,
    this.maxTurns,
    this.mode,
  });
}
