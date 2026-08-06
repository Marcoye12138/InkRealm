import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/ink_colors.dart';
import '../../core/constants/ink_strings.dart' show S;
import '../../core/widgets/wisdom_card.dart';
import '../../services/providers.dart';
import '../../models/zen_message.dart';

/// P3: 墨语 — msg.html 风格对话界面
class WhisperScreen extends ConsumerStatefulWidget {
  const WhisperScreen({super.key});

  @override
  ConsumerState<WhisperScreen> createState() => _WhisperScreenState();
}

class _WhisperScreenState extends ConsumerState<WhisperScreen>
    with TickerProviderStateMixin {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(zenMessagesProvider.notifier).clear();
      ref.read(zenSessionProvider.notifier).reset();
      _sendInitialGreeting();
    });
  }

  Future<void> _sendInitialGreeting() async {
    final pnl = ref.read(pnlProvider);
    String greetingZh;
    String greetingEn;
    String greetingSource;
    if (pnl.percentage > 5) {
      greetingZh = '月盈则食。';
      greetingEn = 'The full moon begins to wane.';
      greetingSource = '《易经》';
    } else if (pnl.percentage < -5) {
      greetingZh = '沉舟侧畔千帆过。';
      greetingEn = 'Beside the sunken ship, a thousand sails pass by.';
      greetingSource = '刘禹锡';
    } else {
      greetingZh = '坐看云起时。';
      greetingEn = 'Sit and watch the clouds arise.';
      greetingSource = '王维';
    }

    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      ref.read(zenMessagesProvider.notifier).setInitial([
        ZenMessage(
          content: greetingZh,
          contentEn: greetingEn,
          source: greetingSource,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ]);
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isSending) return;

    final session = ref.read(zenSessionProvider);
    if (session.isExhausted) return;

    _inputController.clear();
    setState(() => _isSending = true);

    await ref.read(zenMessagesProvider.notifier).sendMessage(text);

    if (mounted) {
      setState(() => _isSending = false);
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _backToHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(zenMessagesProvider);
    final session = ref.watch(zenSessionProvider);
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: InkColors.xuan,
      body: Column(
        children: [
          _buildHeader(topPadding),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
              itemCount: messages.length + (_isSending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < messages.length) {
                  return _buildMessage(messages[index]);
                }
                return _buildTypingIndicator();
              },
            ),
          ),
          // 轮次提示
          if (session.turnCount > 0 && session.remaining <= 3 && !session.isExhausted)
            _buildTurnHint(session.remaining),
          _buildInputArea(bottomPadding, session.isExhausted),
        ],
      ),
    );
  }

  /// 极简顶栏
  Widget _buildHeader(double topPadding) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, topPadding + 20, 24, 18),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: InkColors.liujin.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Center(
        child: const Text(
          'INK REALM \u00b7 BUER',
          style: TextStyle(
            fontFamily: 'Cormorant Garamond',
            fontWeight: FontWeight.w300,
            fontSize: 12,
            letterSpacing: 5,
            color: InkColors.liujin,
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(ZenMessage message) {
    if (message.isUser) return _buildUserMessage(message);
    return _buildBuerResponse(message);
  }

  /// 用户消息：右对齐 + 金色右边线
  Widget _buildUserMessage(ZenMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 50),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: InkColors.liujin,
                width: 1,
              ),
            ),
          ),
          child: Text(
            message.content,
            style: TextStyle(
              fontFamily: 'Noto Serif SC',
              fontWeight: FontWeight.w200,
              fontSize: 14,
              height: 1.7,
              color: InkColors.su.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.08, end: 0, duration: 600.ms);
  }

  /// 不二回复：BuerResponseCard
  Widget _buildBuerResponse(ZenMessage message) {
    return BuerResponseCard(
      poeticEn: message.contentEn ?? message.content,
      originalCn: message.content,
      source: message.source ?? '',
      isChinese: S.isChinese(context),
    );
  }

  /// 等待指示器
  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 50),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return Padding(
            padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: InkColors.liujin.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
            )
                .animate(onPlay: (c) => c.repeat())
                .fadeIn(duration: 400.ms, delay: (i * 200).ms)
                .then()
                .fadeOut(duration: 400.ms),
          );
        }),
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  /// 轮次剩余提示
  Widget _buildTurnHint(int remaining) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        S.turnHint(context, remaining),
        style: TextStyle(
          fontFamily: 'Cormorant Garamond',
          fontWeight: FontWeight.w300,
          fontStyle: FontStyle.italic,
          fontSize: 11,
          letterSpacing: 1.5,
          color: InkColors.liujin.withValues(alpha: 0.4),
        ),
      ),
    );
  }

  /// 输入区：金色下划线 + italic placeholder + 归零按钮
  Widget _buildInputArea(double bottomPadding, bool isExhausted) {
    return Container(
      padding: EdgeInsets.fromLTRB(30, 16, 30, bottomPadding + 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            InkColors.xuan,
            InkColors.xuan.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 输入行
          TextField(
            controller: _inputController,
            enabled: !isExhausted,
            style: const TextStyle(
              fontFamily: 'Cormorant Garamond',
              fontWeight: FontWeight.w300,
              fontSize: 15,
              color: InkColors.su,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: isExhausted
                  ? S.exhaustedHint(context)
                  : S.inputHint(context),
              hintStyle: TextStyle(
                fontFamily: 'Cormorant Garamond',
                fontWeight: FontWeight.w300,
                fontStyle: FontStyle.italic,
                fontSize: 14,
                letterSpacing: 2,
                color: isExhausted
                    ? InkColors.liujin.withValues(alpha: 0.25)
                    : InkColors.su.withValues(alpha: 0.25),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: InkColors.liujin.withValues(alpha: 0.4),
                  width: 0.5,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: InkColors.liujin.withValues(alpha: 0.6),
                  width: 0.5,
                ),
              ),
              disabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: InkColors.liujin.withValues(alpha: 0.15),
                  width: 0.5,
                ),
              ),
            ),
            onSubmitted: (_) => _sendMessage(),
            textInputAction: TextInputAction.send,
          ),

          const SizedBox(height: 12),

          // 归零按钮
          GestureDetector(
            onTap: _backToHome,
            child: Text(
              S.resetButton(context),
              style: const TextStyle(
                fontFamily: 'Noto Serif SC',
                fontWeight: FontWeight.w300,
                fontSize: 10,
                letterSpacing: 6,
                color: Color(0xFF3A362C),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
