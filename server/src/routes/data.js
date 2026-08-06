// P&L 数据处理 — 将冰冷的数字转化为艺术参数

// 内存存储当前用户 P&L
const pnlStore = new Map();

export async function dataRoutes(fastify) {
  // 导入盈亏数据
  fastify.post('/pnl', async (request, reply) => {
    const { percentage, mood, date } = request.body || {};

    if (percentage === undefined) {
      return reply.code(400).send({ error: '需要盈亏百分比' });
    }

    const token = extractToken(request);
    pnlStore.set(token || 'anonymous', {
      percentage: parseFloat(percentage),
      mood: mood || '',
      date: date || new Date().toISOString(),
    });

    return { message: '圆满', percentage };
  });

  // 艺术参数转换 — 核心接口
  // 将 P&L 映射为渲染参数（山水险峻度、墨水扩散系数、古琴音调）
  fastify.get('/art-params', async (request, reply) => {
    const token = extractToken(request);
    const pnl = pnlStore.get(token || 'anonymous');

    if (!pnl) {
      // 默认平静状态
      return {
        ruggedness: 0.2,
        inkDiffusion: 0.6,
        toneMode: 2,
        fogDensity: 0.3,
        waveFrequency: 0.5,
      };
    }

    const p = pnl.percentage;
    const absP = Math.abs(p);

    if (p > 5) {
      // 大盈：奇峰劲松
      return {
        ruggedness: Math.min(absP / 20, 1.0) * 0.4 + 0.6,
        inkDiffusion: 0.3,
        toneMode: 4, // 羽调 — 清冷
        fogDensity: 0.2,
        waveFrequency: 0.3,
      };
    } else if (p < -5) {
      // 大亏：深谷云雾
      return {
        ruggedness: Math.min(absP / 20, 0.8) * 0.5 + 0.3,
        inkDiffusion: 0.8,
        toneMode: 0, // 宫调 — 沉稳
        fogDensity: Math.min(absP / 15, 0.9) * 0.5 + 0.4,
        waveFrequency: 0.1,
      };
    } else {
      // 横盘：平湖秋月
      return {
        ruggedness: 0.2,
        inkDiffusion: 0.6,
        toneMode: 2, // 角调 — 舒展
        fogDensity: 0.3,
        waveFrequency: 0.5,
      };
    }
  });
}

function extractToken(request) {
  const auth = request.headers.authorization || '';
  return auth.replace('Bearer ', '');
}

export { pnlStore };
