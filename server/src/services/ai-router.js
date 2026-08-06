/**
 * AI Router — 多 Provider 链式调用 + 降级机制
 *
 * 按 AI_PROVIDER_ORDER 配置的优先级依次尝试调用 provider
 * 首个成功即返回，全部失败则返回 null（由调用方处理 fallback）
 * 会话管理集中在此模块
 */

import { readFileSync } from 'fs';
import { resolve, dirname } from 'path';
import { fileURLToPath } from 'url';

import * as geminiProvider from './providers/gemini.js';
import * as openaiProvider from './providers/openai.js';
import * as claudeProvider from './providers/claude.js';

// 为 OpenAI 和 Grok 创建独立实例（共用同一适配器代码，但各自状态独立）
const grokProvider = {
  _config: null,
  init(cfg) { this._config = cfg; console.log(`  ✅ ${cfg.name} (${cfg.model}) 已就绪`); return true; },
  isReady() { return this._config !== null; },
  async chat(messages, systemPrompt, genConfig) {
    if (!this._config) return null;
    // 复用 openai 的 chat 逻辑但用自己的 config
    const saved = { ...this._config };
    try {
      const apiMessages = [
        { role: 'system', content: systemPrompt },
        ...messages,
      ];
      const body = {
        model: saved.model,
        messages: apiMessages,
        temperature: genConfig.temperature,
        max_completion_tokens: genConfig.maxTokens,
        response_format: { type: 'json_object' },
      };
      let res = await fetch(`${saved.baseUrl}/chat/completions`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${saved.apiKey}`,
        },
        body: JSON.stringify(body),
      });
      if (!res.ok) {
        const errBody = await res.text();
        if (res.status === 400 && errBody.includes('temperature')) {
          delete body.temperature;
          res = await fetch(`${saved.baseUrl}/chat/completions`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${saved.apiKey}` },
            body: JSON.stringify(body),
          });
          if (!res.ok) {
            const errBody2 = await res.text();
            throw new Error(`${saved.name} API ${res.status}: ${errBody2.slice(0, 200)}`);
          }
        } else {
          throw new Error(`${saved.name} API ${res.status}: ${errBody.slice(0, 200)}`);
        }
      }
      const data = await res.json();
      const text = data.choices?.[0]?.message?.content;
      if (!text) throw new Error(`${saved.name}: empty response`);
      const parsed = JSON.parse(text);
      if (!parsed.original_cn || !parsed.source || !parsed.poetic_en) {
        throw new Error(`Incomplete JSON from ${saved.name}`);
      }
      return { original_cn: parsed.original_cn, source: parsed.source, poetic_en: parsed.poetic_en };
    } catch (err) {
      console.error(`  ⚡ ${saved.name} 调用失败:`, err.message);
      return null;
    }
  },
};

const __dirname = dirname(fileURLToPath(import.meta.url));

// 会话存储: sessionId → { history[], turnCount, usedQuotes, createdAt }
const sessions = new Map();
const SESSION_TTL = 2 * 60 * 60 * 1000; // 2 hours
const MAX_TURNS = 10;

let systemPrompt = '';
let activeProviders = []; // [{ name, instance }]

const GEN_CONFIG = { temperature: 0.85, maxTokens: 2000 };

/**
 * 初始化 AI Router — 启动时调用
 * @returns {{ ready: boolean, providers: string[] }}
 */
export function initAIRouter() {
  // 读取系统提示词
  try {
    const promptPath = resolve(__dirname, '../../../buerPrompt.md');
    systemPrompt = readFileSync(promptPath, 'utf-8');
  } catch (err) {
    console.error('❌ 无法读取 buerPrompt.md:', err.message);
    return { ready: false, providers: [] };
  }

  // 读取调用顺序
  const orderStr = process.env.AI_PROVIDER_ORDER || 'gemini';
  const order = orderStr.split(',').map(s => s.trim().toLowerCase());

  activeProviders = [];

  for (const name of order) {
    switch (name) {
      case 'gemini': {
        const key = process.env.GEMINI_API_KEY;
        if (key && key !== 'your-key-here') {
          if (geminiProvider.init({ apiKey: key })) {
            activeProviders.push({ name: 'gemini', instance: geminiProvider });
          }
        }
        break;
      }
      case 'openai': {
        const key = process.env.OPENAI_API_KEY;
        if (key && key !== 'your-key-here') {
          if (openaiProvider.init({
            apiKey: key,
            baseUrl: 'https://api.openai.com/v1',
            model: process.env.OPENAI_MODEL || 'gpt-4o-mini',
            name: 'OpenAI',
          })) {
            activeProviders.push({ name: 'openai', instance: openaiProvider });
          }
        }
        break;
      }
      case 'grok': {
        const key = process.env.GROK_API_KEY;
        if (key && key !== 'your-key-here') {
          if (grokProvider.init({
            apiKey: key,
            baseUrl: 'https://api.x.ai/v1',
            model: process.env.GROK_MODEL || 'grok-3-mini-fast',
            name: 'Grok',
          })) {
            activeProviders.push({ name: 'grok', instance: grokProvider });
          }
        }
        break;
      }
      case 'claude': {
        const key = process.env.CLAUDE_API_KEY;
        if (key && key !== 'your-key-here') {
          if (claudeProvider.init({
            apiKey: key,
            model: process.env.CLAUDE_MODEL || 'claude-sonnet-4-5-20250929',
          })) {
            activeProviders.push({ name: 'claude', instance: claudeProvider });
          }
        }
        break;
      }
      default:
        console.warn(`  ⚠️ 未知 provider: ${name}，已跳过`);
    }
  }

  const providerNames = activeProviders.map(p => p.name);
  if (providerNames.length > 0) {
    console.log(`🧠 AI 调用链: ${providerNames.join(' → ')} → corpus fallback`);
  } else {
    console.log('🧠 无 AI provider 可用 — 纯本地语料库模式');
  }

  return { ready: providerNames.length > 0, providers: providerNames };
}

/**
 * @returns {boolean} 是否有任何 AI provider 可用
 */
export function isAIReady() {
  return activeProviders.length > 0;
}

/**
 * 获取会话轮次信息
 */
export function getSessionInfo(sessionId) {
  const session = sessions.get(sessionId);
  if (!session) return { turnCount: 0, maxTurns: MAX_TURNS };
  return { turnCount: session.turnCount, maxTurns: MAX_TURNS };
}

/**
 * 递增轮次（corpus fallback 模式使用）
 */
export function incrementTurn(sessionId) {
  let session = sessions.get(sessionId);
  if (!session) {
    session = { history: [], turnCount: 0, usedQuotes: new Set(), createdAt: Date.now() };
    sessions.set(sessionId, session);
  }
  session.turnCount++;
  return session.turnCount;
}

/**
 * 生成 AI 回复 — 链式调用 provider
 * @param {string} sessionId
 * @param {string} message
 * @param {number} pnl
 * @param {string} mood
 * @returns {Promise<{ original_cn, source, poetic_en, sessionId, turnCount, mode } | null>}
 */
export async function generateResponse(sessionId, message, pnl, mood) {
  if (activeProviders.length === 0) return null;

  // 查找/创建 session
  let session = sessions.get(sessionId);
  if (!session) {
    session = { history: [], turnCount: 0, usedQuotes: new Set(), createdAt: Date.now() };
    sessions.set(sessionId, session);
  }

  // 构建上下文化的用户消息
  const contextMessage = `[P&L: ${pnl > 0 ? '+' : ''}${pnl}% | Mood: ${mood || 'unspecified'}]
${message}

(Previously used quotes in this session — DO NOT repeat: ${
    session.usedQuotes.size > 0
      ? [...session.usedQuotes].join('、')
      : 'none'
  })`;

  // 构建完整消息列表
  const messages = [
    ...session.history,
    { role: 'user', content: contextMessage },
  ];

  // 链式调用 provider
  for (const { name, instance } of activeProviders) {
    const result = await instance.chat(messages, systemPrompt, GEN_CONFIG);
    if (result) {
      // 更新 session
      session.history.push(
        { role: 'user', content: contextMessage },
        { role: 'assistant', content: JSON.stringify(result) },
      );
      session.turnCount++;
      session.usedQuotes.add(result.original_cn);

      return {
        original_cn: result.original_cn,
        source: result.source,
        poetic_en: result.poetic_en,
        sessionId,
        turnCount: session.turnCount,
        mode: name,
      };
    }
    // 该 provider 失败，继续尝试下一个
  }

  // 全部 provider 失败
  return null;
}

/**
 * 清理过期会话
 */
export function cleanupSessions() {
  const now = Date.now();
  let cleaned = 0;
  for (const [id, session] of sessions) {
    if (now - session.createdAt > SESSION_TTL) {
      sessions.delete(id);
      cleaned++;
    }
  }
  if (cleaned > 0) {
    console.log(`🧹 清理 ${cleaned} 个过期会话`);
  }
}
