import { createWriteStream, readFileSync, existsSync, mkdirSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const LOG_DIR = join(__dirname, '../../logs');
const LOG_FILE = join(LOG_DIR, 'launches.jsonl');

// 确保日志目录存在
if (!existsSync(LOG_DIR)) {
  mkdirSync(LOG_DIR, { recursive: true });
}

// 追加写入流
const logStream = createWriteStream(LOG_FILE, { flags: 'a' });

export async function analyticsRoutes(fastify) {
  // POST /launch — 记录启动事件
  fastify.post('/launch', async (request, reply) => {
    const { platform, osVersion, appVersion, locale, timezone } = request.body || {};
    const ip = request.headers['x-forwarded-for']?.split(',')[0]?.trim() || request.ip;

    const record = {
      ip,
      platform: platform || 'unknown',
      osVersion: osVersion || '',
      appVersion: appVersion || '',
      locale: locale || '',
      timezone: timezone || '',
      timestamp: new Date().toISOString(),
    };

    logStream.write(JSON.stringify(record) + '\n');
    reply.code(204).send();
  });

  // GET /stats — 统计概览
  fastify.get('/stats', async (request, reply) => {
    if (!existsSync(LOG_FILE)) {
      return { total: 0, todayCount: 0, platforms: { ios: 0, android: 0 }, recentLaunches: [] };
    }

    const lines = readFileSync(LOG_FILE, 'utf-8')
      .split('\n')
      .filter(Boolean);

    const records = lines.map(line => {
      try { return JSON.parse(line); } catch { return null; }
    }).filter(Boolean);

    const today = new Date().toISOString().slice(0, 10);
    const todayCount = records.filter(r => r.timestamp?.startsWith(today)).length;

    const platforms = { ios: 0, android: 0 };
    for (const r of records) {
      if (r.platform === 'ios') platforms.ios++;
      else if (r.platform === 'android') platforms.android++;
    }

    const recentLaunches = records.slice(-20).reverse();

    return {
      total: records.length,
      todayCount,
      platforms,
      recentLaunches,
    };
  });
}
