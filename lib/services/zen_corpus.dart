import 'dart:math';
import '../models/pnl_data.dart';

/// 双语文本对（含出处与英文解读）
class BilingualText {
  final String zh;
  final String en;
  final String source;
  final String interpretationEn;
  const BilingualText(this.zh, this.en, {this.source = '', this.interpretationEn = ''});
}

/// 离线禅师语料库 — 当后端不可用时的本地降级方案
/// 语料按交易心理状态分类（中英双语 + 出处 + 解读）
class ZenCorpus {
  ZenCorpus._();

  static final _random = Random();

  /// 根据 P&L 状态获取对应语录
  static String getQuote(PnlState state) {
    final pool = _corpus[state]!;
    return pool[_random.nextInt(pool.length)];
  }

  /// 根据 P&L 百分比获取禅师双语回复（含出处和解读）
  static BilingualText getResponse(String userMessage, double pnl) {
    if (pnl > 5) return _greedResponses[_random.nextInt(_greedResponses.length)];
    if (pnl < -5) return _fearResponses[_random.nextInt(_fearResponses.length)];
    return _anxietyResponses[_random.nextInt(_anxietyResponses.length)];
  }

  static const _greedResponses = [
    BilingualText('亢龙有悔，盈不可久。', 'The dragon at its peak meets regret. Fullness cannot endure.',
        source: '《易经·乾卦》', interpretationEn: 'At the summit, the wind howls loudest and the ground is thinnest beneath your feet. Do not mistake the tide\'s gift for your own power.'),
    BilingualText('持而盈之，不如其已。', 'To hold and overfill—better to have stopped in time.',
        source: '《道德经》', interpretationEn: 'When the cup is full, the next drop spills. The finest art is turning away before the overflow.'),
    BilingualText('飘风不终朝，骤雨不终日。', 'A gust does not last the morning. A downpour does not last the day.',
        source: '《道德经》', interpretationEn: 'No extreme endures. After every crescendo, silence follows.'),
    BilingualText('甚爱必大费，多藏必厚亡。', 'Deep attachment demands heavy cost. Great hoarding invites great loss.',
        source: '《道德经》', interpretationEn: 'The tighter you cling, the deeper the wound when it slips away.'),
    BilingualText('日中则昃，月盈则食。', 'The sun at noon begins to set. The full moon begins to wane.',
        source: '《易经》', interpretationEn: 'At the very peak of brightness, the descent has already begun. Can you feel it?'),
    BilingualText('满招损，谦受益。', 'Fullness invites loss. Humility receives gain.',
        source: '《尚书》', interpretationEn: 'Only the empty cup can be filled. Only the open hand can receive.'),
    BilingualText('螳螂捕蝉，黄雀在后。', 'The mantis stalks the cicada, unaware of the oriole behind.',
        source: '《庄子》', interpretationEn: 'While your eyes fix on the prize ahead, what gathers behind you, unseen?'),
    BilingualText('小利滞大谋。', 'Small gains obstruct great vision.',
        source: '《论语》', interpretationEn: 'Those who chase every ripple will never see the wave.'),
    BilingualText('见好就收，功成身退。', 'Know when to stop. Withdraw at the height of achievement.',
        source: '《老子》', interpretationEn: 'The art of departure far exceeds the art of entry.'),
    BilingualText('祸莫大于轻敌。', 'No calamity greater than underestimating the adversary.',
        source: '《老子》', interpretationEn: 'Never believe the tides have learned to obey you.'),
  ];

  static const _fearResponses = [
    BilingualText('一切有为法，如梦幻泡影。', 'All conditioned things are like dreams, illusions, bubbles, shadows.',
        source: '《金刚经》', interpretationEn: 'The flickering numbers on your screen are merely light and shadow. When they vanish, you remain—neither more nor less.'),
    BilingualText('过去心不可得，现在心不可得。', 'The past mind cannot be grasped. The present mind cannot be grasped.',
        source: '《金刚经》', interpretationEn: 'That mistake is already ash. Do not let a dead moment strangle the living one.'),
    BilingualText('大地宽厚，能载万物。', 'The earth is vast and generous—it carries all things.',
        source: '《易经》', interpretationEn: 'A crack in the earth is not the end of the earth. As long as you stand, there is a path.'),
    BilingualText('塞翁失马，焉知非福。', 'The old man lost his horse—who knows if it wasn\'t a blessing?',
        source: '《淮南子》', interpretationEn: 'Today\'s loss may be tomorrow\'s salvation. Fortune wears many disguises.'),
    BilingualText('定能生慧，静能生力。', 'Stillness gives birth to wisdom. Quiet gives birth to strength.',
        source: '佛语', interpretationEn: 'After a fall, be still. Wisdom only returns in silence.'),
    BilingualText('沉舟侧畔千帆过。', 'Beside the sunken ship, a thousand sails pass by.',
        source: '刘禹锡', interpretationEn: 'Do not drown beside a wreck. The horizon is alive with sails.'),
    BilingualText('留得青山在，不怕没柴烧。', 'While green hills remain, there is no fear of lacking firewood.',
        source: '民谚', interpretationEn: 'While you still stand, you still hold the power to begin again.'),
    BilingualText('回头是岸。', 'Turn your head, and the shore is there.',
        source: '佛语', interpretationEn: 'There is no shame in turning back. The shame is in drowning out of stubbornness.'),
    BilingualText('凡所有相，皆是虚妄。', 'All that has form is illusion.',
        source: '《金刚经》', interpretationEn: 'That feeling of the world ending—it is your mind painting phantoms. The world remains.'),
    BilingualText('流水不争先。', 'Flowing water does not race to be first.',
        source: '《老子》', interpretationEn: 'Let the rushing ones go ahead. Those who endure are the ones who remain.'),
  ];

  static const _anxietyResponses = [
    BilingualText('潜龙勿用，阳气潜藏。', 'The hidden dragon does not act. Its energy lies dormant.',
        source: '《易经》', interpretationEn: 'When you cannot see the path, stillness is the highest action.'),
    BilingualText('善战者，立于不败之地。', 'The skilled warrior takes position where defeat is impossible.',
        source: '《孙子兵法》', interpretationEn: 'First, ensure you cannot fall. Only then consider how to rise. Do not swing blindly in the fog.'),
    BilingualText('静胜躁，寒胜热。', 'Stillness conquers agitation. Cold conquers heat.',
        source: '《道德经》', interpretationEn: 'The louder the noise around you, the colder your heart must become. Agitation is the silent killer.'),
    BilingualText('弱水三千，只取一瓢。', 'Though the waters stretch three thousand li, take only one ladle.',
        source: '《红楼梦》', interpretationEn: 'Infinite opportunities flow past. Take only yours. One ladle is enough.'),
    BilingualText('宁静致远。', 'In tranquility, one reaches far.',
        source: '诸葛亮', interpretationEn: 'Only a settled mind can perceive what lies beneath the surface.'),
    BilingualText('坐看云起时。', 'Sit and watch the clouds arise.',
        source: '王维', interpretationEn: 'Waves are like clouds—formless, ever-changing. Sit and observe. Do not try to grasp them.'),
    BilingualText('磨刀不误砍柴工。', 'Sharpening the blade does not delay the woodcutter\'s work.',
        source: '民谚', interpretationEn: 'An afternoon spent sharpening your mind may save you a month of wounds.'),
    BilingualText('千经万典，不如守一。', 'A thousand scriptures cannot match devotion to one.',
        source: '禅语', interpretationEn: 'Master one stroke rather than dabble in ten thousand.'),
    BilingualText('知其白，守其黑。', 'Know the bright, yet keep to the dark.',
        source: '《道德经》', interpretationEn: 'See through the glitter. Hold fast to the quiet solitude within.'),
    BilingualText('静观其变。', 'Watch in stillness as things transform.',
        source: '兵法', interpretationEn: 'Acting in fog only reveals your position. Wait for the wind. Wait for clarity.'),
  ];

  static const Map<PnlState, List<String>> _corpus = {
    PnlState.euphoric: [
      '亢龙有悔，盈不可久。站在巅峰时，风最大，脚下最虚。',
      '持而盈之，不如其已。最好的止盈，是还未溢出时的转身。',
      '飘风不终朝，骤雨不终日。极端行情绝不会持续太久。',
      '祸莫大于不知足。最大的风险不是亏损，而是赚了还想要更多的妄念。',
      '骄兵必败，知足不辱。当你觉得自己是上帝时，市场正准备教你做人。',
    ],
    PnlState.positive: [
      '满招损，谦受益。保持空杯的心，利润才会不断注入。',
      '水能载舟，亦能覆舟。杠杆是水，能让你暴富，也能拍碎在水底。',
      '登高必自卑。飞得再高，也要记得脚下的起点。',
      '竭泽而渔，明年无鱼。想掏空市场所有利润？你也待不了多久。',
      '欲速则不达。越想快点翻盘，操作越凌乱。慢下来，才是最快。',
    ],
    PnlState.neutral: [
      '静观其变。迷雾中开火，只会暴露自己的位置。',
      '宁静致远。心沉下去，才能看到波形底下的长线。',
      '坐看云起时。波动就像云，无序且多变。',
      '弱水三千，只取一瓢。市场机会无穷，守住你那一瓢。',
      '磨刀不误砍柴工。不看盘的下午，可能让你少亏一个月。',
    ],
    PnlState.negative: [
      '山不转路转，路不转心转。市场没按剧本走？那就撕掉剧本。',
      '胜人者有力，自胜者强。巨亏面前不自乱阵脚，才是真正的强者。',
      '过去心不可得。那个错误的单子已经死了。',
      '塞翁失马，焉知非福。今天的亏损，可能让你避开明天的灭顶之灾。',
      '沉舟侧畔千帆过。外面的世界，机会依然如帆影点点。',
    ],
    PnlState.fearful: [
      '一切有为法，如梦幻泡影。屏幕上的红绿数字只是光电幻影。',
      '大地宽厚，能载万物。亏损只是大地的一道裂缝，不是终点。',
      '留得青山在，不怕没柴烧。本金还在，你就拥有改变命运的力量。',
      '泰山崩于前而色不变。哪怕账户腰斩，呼吸频率也不该有任何改变。',
      '凡所有相，皆是虚妄。那种世界末日感，只是大脑制造的幻觉。',
    ],
  };

  /// 收盘归零语录
  static const resetQuotes = [
    '结庐在人境，而无车马喧。让华尔街的嘈杂留在门外。',
    '宠辱不惊，闲看庭前花开落。',
    '万事随缘，随遇而安。今天的得失已成定局。',
    '归家稳坐，莫问前程。回到你的本心，那才是最稳的底仓。',
    '空杯心态。把心里的数字倒空，才能装得下明天的机会。',
    '万里无云万里天。云散了，蓝天一直都在。',
    '独钓寒江雪。守住这份孤独。孤独是交易员的护城河。',
    '采菊东篱下。离开屏幕，去感受一朵花，去呼吸一阵风。',
    '虚室生白。把脑子里的噪音清空，灵感自然会冒出来。',
    '万象皆空。关掉电源，那一切光影色彩，本就不存在。',
  ];
}
