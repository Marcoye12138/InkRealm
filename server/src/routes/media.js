import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);
const calmData = JSON.parse(
  readFileSync(join(__dirname, '../../calm.json'), 'utf8')
);

const CALLIGRAPHY_DATA = [
  { character: '定', english: 'Stillness' },
  { character: '静', english: 'Silence' },
  { character: '息', english: 'Breath' },
  { character: '空', english: 'Void' },
  { character: '止', english: 'Cease' },
  { character: '平', english: 'Equilibrium' },
  { character: '安', english: 'Serenity' },
  { character: '淡', english: 'Muted' },
  { character: '宁', english: 'Tranquility' },
  { character: '默', english: 'Laconic' },
  { character: '观', english: 'Observe' },
  { character: '悟', english: 'Enlighten' },
  { character: '觉', english: 'Aware' },
  { character: '明', english: 'Lucidity' },
  { character: '真', english: 'Essence' },
  { character: '玄', english: 'Mystery' },
  { character: '微', english: 'Subtle' },
  { character: '通', english: 'Clarity' },
  { character: '彻', english: 'Insight' },
  { character: '智', english: 'Wisdom' },
  { character: '道', english: 'The Way' },
  { character: '势', english: 'Momentum' },
  { character: '无', english: 'Non-being' },
  { character: '流', english: 'Flow' },
  { character: '变', english: 'Change' },
  { character: '顺', english: 'Accordance' },
  { character: '化', english: 'Evolve' },
  { character: '和', english: 'Harmony' },
  { character: '随', english: 'Follow' },
  { character: '气', english: 'Vitality' },
  { character: '舍', english: 'Relinquish' },
  { character: '忘', english: 'Oblivion' },
  { character: '零', english: 'Zero' },
  { character: '解', english: 'Release' },
  { character: '离', english: 'Detach' },
  { character: '轻', english: 'Light' },
  { character: '断', english: 'Sever' },
  { character: '洗', english: 'Purify' },
  { character: '隐', english: 'Retraction' },
  { character: '律', english: 'Discipline' },
  { character: '固', english: 'Solid' },
  { character: '毅', english: 'Resilience' },
  { character: '诚', english: 'Sincerity' },
  { character: '勤', english: 'Persistence' },
  { character: '慎', english: 'Cautious' },
  { character: '忍', english: 'Forbear' },
  { character: '恒', english: 'Constant' },
  { character: '归', english: 'Return' },
];

export async function mediaRoutes(fastify) {
  // 随机返回临摹汉字 + 英文注脚
  fastify.get('/calligraphy', async (request, reply) => {
    const item = CALLIGRAPHY_DATA[Math.floor(Math.random() * CALLIGRAPHY_DATA.length)];
    return item;
  });

  // 获取古琴音色参数
  // 根据 P&L 曲线分发对应的音频参数
  fastify.get('/audio', async (request, reply) => {
    const pnl = parseFloat(request.query.pnl) || 0;
    const absP = Math.abs(pnl);

    // 五音映射: 宫(0)=沉稳 商(1)=悲凉 角(2)=舒展 徵(3)=明亮 羽(4)=清冷
    let toneMode, bpm, velocity;

    if (pnl > 5) {
      toneMode = 4;  // 羽调 — 清冷，对冲亢奋
      bpm = 66;
      velocity = 0.4; // 轻拨
    } else if (pnl < -5) {
      toneMode = 0;  // 宫调 — 沉稳，安抚恐惧
      bpm = 60;
      velocity = 0.6; // 中等力度
    } else {
      toneMode = 2;  // 角调 — 舒展
      bpm = 64;
      velocity = 0.5;
    }

    return {
      toneMode,
      toneName: ['宫', '商', '角', '徵', '羽'][toneMode],
      bpm,
      velocity,
      // MIDI 参数
      midiParams: {
        rootNote: [60, 62, 64, 67, 69][toneMode], // C D E G A
        scale: 'pentatonic',
        octaveRange: [3, 5],
        reverbLevel: pnl < -5 ? 0.7 : 0.4,
      },
    };
  });

  // 保存结界海报 — 合成今日复盘结果
  fastify.post('/poster', async (request, reply) => {
    const { character, quote, date } = request.body || {};

    // MVP 阶段返回海报配置数据，实际合成在客户端完成
    return {
      message: '圆满',
      poster: {
        character: character || '定',
        quote: quote || '宠辱不惊，闲看庭前花开落。',
        date: date || new Date().toISOString().split('T')[0],
        seal: '界',
        slogan: '在数字的尽头，见本心。',
        style: {
          background: '#1A1A1B',
          textColor: '#F2F0E9',
          sealColor: '#9E2A2B',
          goldAccent: '#C5A059',
        },
      },
    };
  });

  // curveShape 映射 — calm.json 描述性名称 → 客户端曲线风格
  const CURVE_SHAPE_MAP = {
    'strong_rally_with_pullback': 'rise_then_fall',
    'gentle_uptrend': 'gentle_rise',
    'sideways_oscillation': 'stillness',
    'gentle_downtrend_with_bounces': 'dip_recover',
    'sharp_decline_with_hope': 'deep_valley',
  };

  // 静心数据 — 从 calm.json 加载，每次随机选取 1 组
  fastify.get('/calming', async (request, reply) => {
    const pnl = parseFloat(request.query.pnl) || 0;

    let categoryId;
    if (pnl > 5) categoryId = 'bigWin';
    else if (pnl > 0) categoryId = 'smallWin';
    else if (pnl === 0) categoryId = 'flat';
    else if (pnl > -10) categoryId = 'smallLoss';
    else categoryId = 'bigLoss';

    const category = calmData.categories.find(c => c.id === categoryId);
    const sets = category.sets;
    const pick = sets[Math.floor(Math.random() * sets.length)];

    return {
      title: pick.title,
      subtitle: pick.sub,
      text: pick.text,
      source: pick.source,
      curveStyle: CURVE_SHAPE_MAP[category.curveShape] || 'stillness',
      music: pick.music,
    };
  });

  // 年度归零回顾 — 修心轨迹
  fastify.get('/archive', async (request, reply) => {
    // MVP 返回模拟数据
    return {
      totalSessions: 42,
      flowMinutes: 1260,
      balancedDays: 28,
      favoriteQuote: '宠辱不惊，闲看庭前花开落。',
      mostUsedCharacter: '定',
      emotionJourney: [
        { month: '2025-01', avgPnl: 2.3, sessions: 8 },
        { month: '2025-02', avgPnl: -1.5, sessions: 6 },
      ],
    };
  });
}
