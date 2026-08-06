import { v4 as uuidv4 } from 'uuid';

// 内存存储（MVP 阶段）
const sessions = new Map();

export async function authRoutes(fastify) {
  // 匿名登录 — 使用设备ID生成Token
  fastify.post('/login', async (request, reply) => {
    const { deviceId } = request.body || {};
    if (!deviceId) {
      return reply.code(400).send({ error: '需要设备标识' });
    }

    const token = uuidv4();
    sessions.set(token, {
      deviceId,
      createdAt: new Date().toISOString(),
      settings: {
        inkDensity: 0.7,
        guqinVolume: 0.5,
        hapticEnabled: true,
      },
    });

    return { token, message: '入界成功' };
  });

  // 偏好同步
  fastify.get('/settings', async (request, reply) => {
    const token = extractToken(request);
    const session = sessions.get(token);
    if (!session) return reply.code(401).send({ error: '未入界' });

    return session.settings;
  });

  fastify.patch('/settings', async (request, reply) => {
    const token = extractToken(request);
    const session = sessions.get(token);
    if (!session) return reply.code(401).send({ error: '未入界' });

    Object.assign(session.settings, request.body);
    return { message: '圆满', settings: session.settings };
  });

  // 隐私抹除 — 一键物理删除
  fastify.delete('/wipe', async (request, reply) => {
    const token = extractToken(request);
    sessions.delete(token);
    return { message: '万象皆空' };
  });
}

function extractToken(request) {
  const auth = request.headers.authorization || '';
  return auth.replace('Bearer ', '');
}

export { sessions };
