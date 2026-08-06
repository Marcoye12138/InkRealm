import { v4 as uuidv4 } from 'uuid';
import { generateResponse as generateCorpusResponse, getDailyQuote } from '../services/zen-master.js';
import {
  isAIReady,
  generateResponse as generateAIResponse,
  getSessionInfo,
  incrementTurn,
} from '../services/ai-router.js';

const MAX_TURNS = 10;

export async function zenRoutes(fastify) {
  // 发起禅问 — 核心对话接口（AI 链式调用 + corpus fallback）
  fastify.post('/chat', async (request, reply) => {
    const { message, pnl, mood, sessionId: incomingSessionId } = request.body || {};

    if (!message) {
      return reply.code(400).send({ error: '请说出你的心境' });
    }

    const pnlValue = parseFloat(pnl) || 0;
    const sessionId = incomingSessionId || uuidv4();

    // 检查轮次限制
    const info = getSessionInfo(sessionId);
    if (info.turnCount >= MAX_TURNS) {
      return reply.code(403).send({
        error: '本轮对谈已圆满',
        sessionId,
        turnCount: info.turnCount,
        maxTurns: MAX_TURNS,
      });
    }

    // "呼吸延迟" — 模拟禅思（0.5-1.0秒）
    const delay = 500 + Math.random() * 500;
    await new Promise(resolve => setTimeout(resolve, delay));

    // 尝试 AI 链式调用
    if (isAIReady()) {
      const aiResult = await generateAIResponse(
        sessionId, message, pnlValue, mood || ''
      );

      if (aiResult) {
        return {
          original_cn: aiResult.original_cn,
          source: aiResult.source,
          poetic_en: aiResult.poetic_en,
          sessionId: aiResult.sessionId,
          turnCount: aiResult.turnCount,
          maxTurns: MAX_TURNS,
          mode: aiResult.mode,
        };
      }
    }

    // Fallback: 本地语料库
    const result = generateCorpusResponse(message, pnlValue);
    const newTurnCount = incrementTurn(sessionId);

    return {
      original_cn: result.quoteCn,
      source: result.source,
      poetic_en: result.quoteEn,
      sessionId,
      turnCount: newTurnCount,
      maxTurns: MAX_TURNS,
      mode: 'corpus',
    };
  });

  // 获取每日金句
  fastify.get('/quote', async (request, reply) => {
    const pnl = parseFloat(request.query.pnl) || 0;
    const result = getDailyQuote(pnl);

    return {
      quote: result.quote,
      quoteEn: result.quoteEn,
      source: result.source,
      interpretation: result.interpretation,
      interpretationEn: result.interpretationEn,
    };
  });

  // 流式对话（SSE） — 文字逐字浮现
  fastify.get('/stream', async (request, reply) => {
    const { message, pnl } = request.query;
    const pnlValue = parseFloat(pnl) || 0;
    const result = generateCorpusResponse(message || '你好', pnlValue);

    reply.raw.writeHead(200, {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache',
      'Connection': 'keep-alive',
    });

    const text = result.quoteCn || '';
    const chars = text.split('');
    for (let i = 0; i < chars.length; i++) {
      await new Promise(resolve => setTimeout(resolve, 80 + Math.random() * 40));
      reply.raw.write(`data: ${JSON.stringify({ char: chars[i], index: i })}\n\n`);
    }

    reply.raw.write('data: [DONE]\n\n');
    reply.raw.end();
  });
}
