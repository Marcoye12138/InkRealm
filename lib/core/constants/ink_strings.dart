import 'package:flutter/widgets.dart';

/// 墨界国际化文案 — 轻量级 S 类
class S {
  S._();

  static bool isChinese(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'zh';

  // ---- 通用 ----
  static String appName(BuildContext c) => isChinese(c) ? '墨界' : 'Inkrealm';
  static String appNameSub(BuildContext c) => isChinese(c) ? 'Ink Realm' : '';
  static String slogan(BuildContext c) =>
      isChinese(c) ? '在数字的尽头，见本心。' : 'Beyond Numbers, Finding Self.';
  static String touchToEnter(BuildContext c) =>
      isChinese(c) ? '触碰光影，开启结界' : 'Touch the light to enter';

  // ---- 静心 ----
  static String calmingTitle(BuildContext c) =>
      isChinese(c) ? '静心 / Calming' : 'Calming';
  static String breathIn(BuildContext c) =>
      isChinese(c) ? '吸 · · · · ·' : 'In · · · · ·';
  static String breathOut(BuildContext c) =>
      isChinese(c) ? '· · · · · 呼' : '· · · · · Out';

  // ---- 入界 (Gateway) ----
  static String gatewayZh(BuildContext c) => isChinese(c) ? '入界' : '';
  static String gatewayEn(BuildContext c) => 'The Gateway';
  static String grindInk(BuildContext c) =>
      isChinese(c) ? '静心磨墨，以待入定' : 'Grind the ink, still the mind';
  static String grindComplete(BuildContext c) =>
      isChinese(c) ? '墨已成，心已定' : 'The ink is ready, the mind is still';

  // ---- 化境 (Realm) ----
  static String realmZh(BuildContext c) => isChinese(c) ? '化境' : '';
  static String realmEn(BuildContext c) => 'The Realm';
  static String longPressHint(BuildContext c) =>
      isChinese(c) ? '长按拨开云雾' : 'Long press to clear the fog';
  static String enterWhisper(BuildContext c) =>
      isChinese(c) ? '对谈不二' : 'Converse with Buer';

  // ---- 墨语 (Whisper) ----
  static String turnHint(BuildContext c, int remaining) => isChinese(c)
      ? '还有 $remaining 次对谈'
      : '$remaining contemplation${remaining == 1 ? '' : 's'} remain';
  static String inputHint(BuildContext c) =>
      isChinese(c) ? '墨入虚空，且听不二' : 'Ink into the void, listen to Buer';
  static String exhaustedHint(BuildContext c) =>
      isChinese(c) ? '本轮对谈已圆满' : 'This dialogue has reached completion.';
  static String resetButton(BuildContext c) =>
      isChinese(c) ? '归 零' : 'R E S E T';

  // ---- 归零 (Void) ----
  static String voidZh(BuildContext c) => isChinese(c) ? '归零' : '';
  static String voidEn(BuildContext c) => 'The Void';
  static String traceHint(BuildContext c, String char) =>
      isChinese(c) ? '临摹此字，归于虚空 · $char' : 'Trace this character · $char';
  static String dissolveButton(BuildContext c) =>
      isChinese(c) ? '化 烟 归 零' : 'D I S S O L V E';
  static String shareLabel(BuildContext c) =>
      isChinese(c) ? '分享' : 'Share';
  static String saveToAlbum(BuildContext c) =>
      isChinese(c) ? '存入相册' : 'Save to Album';
  static String setWallpaper(BuildContext c) =>
      isChinese(c) ? '设为壁纸' : 'Set as Wallpaper';
  static String savedToAlbum(BuildContext c) =>
      isChinese(c) ? '已存入相册' : 'Saved to album';
  static String savedSetWallpaper(BuildContext c) =>
      isChinese(c) ? '已存入相册，请前往设置中设为壁纸' : 'Saved to album. Set as wallpaper in Settings.';

  // ---- 首页 (Home) ----
  static String pnlLabel(BuildContext c) =>
      isChinese(c) ? '今日盈亏' : "Today's P&L";
  static String currentMood(BuildContext c) =>
      isChinese(c) ? '此刻心境' : 'Current Mood';
  static String enterButton(BuildContext c) =>
      isChinese(c) ? '入 界' : 'E N T E R';
  static List<String> moods(BuildContext c) => isChinese(c)
      ? ['平静', '焦虑', '兴奋', '愤怒', '疲惫', '迷茫']
      : ['Calm', 'Anxious', 'Excited', 'Angry', 'Tired', 'Lost'];

}

/// 不翻译的常量（字库 + 映射）
class InkStrings {
  InkStrings._();

  static const List<String> traceCharacters = [
    '定', '静', '息', '空', '止', '平', '安', '淡', '宁', '默',
    '观', '悟', '觉', '明', '真', '玄', '微', '通', '彻', '智',
    '道', '势', '无', '流', '变', '顺', '化', '和', '随', '气',
    '舍', '忘', '零', '解', '离', '轻', '断', '洗', '隐',
    '律', '固', '毅', '诚', '勤', '慎', '忍', '恒', '归',
  ];

  static const Map<String, String> traceCharactersEn = {
    '定': 'Stillness', '静': 'Silence', '息': 'Breath', '空': 'Void',
    '止': 'Cease', '平': 'Equilibrium', '安': 'Serenity', '淡': 'Muted',
    '宁': 'Tranquility', '默': 'Laconic', '观': 'Observe', '悟': 'Enlighten',
    '觉': 'Aware', '明': 'Lucidity', '真': 'Essence', '玄': 'Mystery',
    '微': 'Subtle', '通': 'Clarity', '彻': 'Insight', '智': 'Wisdom',
    '道': 'The Way', '势': 'Momentum', '无': 'Non-being', '流': 'Flow',
    '变': 'Change', '顺': 'Accordance', '化': 'Evolve', '和': 'Harmony',
    '随': 'Follow', '气': 'Vitality', '舍': 'Relinquish', '忘': 'Oblivion',
    '零': 'Zero', '解': 'Release', '离': 'Detach', '轻': 'Light',
    '断': 'Sever', '洗': 'Purify', '隐': 'Retraction',
    '律': 'Discipline', '固': 'Solid', '毅': 'Resilience', '诚': 'Sincerity',
    '勤': 'Persistence', '慎': 'Cautious', '忍': 'Forbear', '恒': 'Constant',
    '归': 'Return',
  };
}
