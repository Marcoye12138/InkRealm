import Fastify from 'fastify';
import cors from '@fastify/cors';
import { authRoutes } from './routes/auth.js';
import { dataRoutes } from './routes/data.js';
import { zenRoutes } from './routes/zen.js';
import { mediaRoutes } from './routes/media.js';
import { analyticsRoutes } from './routes/analytics.js';
import { initAIRouter, cleanupSessions } from './services/ai-router.js';

const fastify = Fastify({ logger: true });

// CORS
await fastify.register(cors, { origin: true });

// 自定义状态码语义
fastify.addHook('onSend', async (request, reply, payload) => {
  // 200 = 圆满, 401 = 未入界, 500 = 妄念
  return payload;
});

// 路由注册
fastify.register(authRoutes, { prefix: '/v1/auth' });
fastify.register(dataRoutes, { prefix: '/v1/data' });
fastify.register(zenRoutes, { prefix: '/v1/zen' });
fastify.register(mediaRoutes, { prefix: '/v1/media' });
fastify.register(analyticsRoutes, { prefix: '/v1/analytics' });

// 健康检查
fastify.get('/health', async () => ({ status: '圆满', timestamp: new Date().toISOString() }));

// 启动
const start = async () => {
  try {
    // 初始化 AI Router（多 provider 链式调用）
    const { ready, providers } = initAIRouter();
    console.log(`🧠 对话模式: ${ready ? `AI 链 (${providers.join(' → ')})` : '本地语料库'}`);

    // 定期清理过期会话（每 30 分钟）
    setInterval(cleanupSessions, 30 * 60 * 1000);

    await fastify.listen({ port: 3000, host: '0.0.0.0' });
    console.log('🏔️  墨界后端已启动 — http://localhost:3000');
  } catch (err) {
    fastify.log.error(err);
    process.exit(1);
  }
};

start();
