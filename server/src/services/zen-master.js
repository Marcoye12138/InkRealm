/**
 * AI 禅师"不二" (Master Buer) 对话引擎
 *
 * MVP 阶段使用本地语料库进行规则匹配
 * 未来可接入 OpenAI/Gemini API + RAG 向量数据库
 *
 * 核心哲学架构：三位一体 (The Triple-Logic)
 * - 道家（空性层）：处理"得失心"
 * - 兵法（势能层）：处理"进退感"
 * - 禅宗（当下层）：处理"执行力"
 */

import { corpus, getCategoryForPnl, getRandomQuote } from '../data/corpus.js';

// 情绪关键词检测
const EXTREME_KEYWORDS = ['fuck', 'shit', '绝望', '崩溃', '完蛋', '爆仓', '死', '毁'];
const GREED_KEYWORDS = ['赚', '暴富', '翻倍', '上帝', '天才', '最强'];
const FEAR_KEYWORDS = ['亏', '割肉', '输', '完了', '怎么办', '害怕', '焦虑'];

/**
 * 生成禅师回复（四字段 Wisdom Card 格式）
 * @param {string} userMessage - 用户输入
 * @param {number} pnl - 当日盈亏百分比
 * @returns {{ quoteEn: string, quoteCn: string, source: string, interpretation: string, mode: string }}
 */
export function generateResponse(userMessage, pnl) {
  const msg = userMessage.toLowerCase();

  // 检测极端情绪 → 触发公案模式
  if (EXTREME_KEYWORDS.some(k => msg.includes(k))) {
    const koan = _koanResponse();
    return {
      quoteEn: koan.en,
      quoteCn: koan.zh,
      source: '禅宗公案',
      interpretation: koan.interpretation,
      mode: 'koan',
    };
  }

  // 关键词情绪覆盖
  let category = getCategoryForPnl(pnl);
  if (GREED_KEYWORDS.some(k => msg.includes(k))) category = 'greed';
  if (FEAR_KEYWORDS.some(k => msg.includes(k))) category = 'fear';

  // 获取对应语料
  const quote = getRandomQuote(category);

  return {
    quoteEn: quote.quoteEn,
    quoteCn: quote.quote,
    source: quote.source,
    interpretation: quote.zenInterpretationEn,
    mode: 'normal',
  };
}

/**
 * 公案模式 — 极端情绪触发（双语）
 */
function _koanResponse() {
  const koans = [
    { zh: '如何是佛？干屎橛。', en: 'What is Buddha? A dried piece of dung.', interpretation: 'Your numbers, from the universe\'s view—what difference do they make? Let them go. Have some tea.' },
    { zh: '风动？幡动？心动。', en: 'Is the wind moving? The flag? Neither. It is your mind that moves.', interpretation: 'Nothing outside you has changed. The storm is entirely within. Be still, and watch it pass.' },
    { zh: '一指禅。', en: 'One-finger Zen.', interpretation: 'Place your attention on a single finger. Feel it. Everything else is phantasm.' },
    { zh: '庭前柏树子。', en: 'The cypress tree in the courtyard.', interpretation: 'Do not ask why. Go look at the tree outside your window. That is the only answer.' },
    { zh: '吃茶去。', en: 'Go drink tea.', interpretation: 'Whatever you just endured, right now, all you need is one cup of tea.' },
  ];
  return koans[Math.floor(Math.random() * koans.length)];
}


/**
 * 生成每日金句（双语）
 */
export function getDailyQuote(pnl) {
  const category = getCategoryForPnl(pnl);
  const quote = getRandomQuote(category);
  return {
    quote: quote.quote,
    quoteEn: quote.quoteEn,
    source: quote.source,
    interpretation: quote.zenInterpretation,
    interpretationEn: quote.zenInterpretationEn,
  };
}
