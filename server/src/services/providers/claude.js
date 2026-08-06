/**
 * Claude (Anthropic) Provider 适配器
 *
 * 使用 Anthropic Messages API
 * Node 22 原生 fetch，无需额外依赖
 */

let config = null;

/**
 * 初始化 provider
 * @param {{ apiKey: string, model: string }} cfg
 * @returns {boolean}
 */
export function init(cfg) {
  config = cfg;
  console.log(`  ✅ Claude (${cfg.model}) 已就绪`);
  return true;
}

/**
 * @returns {boolean}
 */
export function isReady() {
  return config !== null;
}

/**
 * 发送对话请求
 * @param {Array<{ role: string, content: string }>} messages
 * @param {string} systemPrompt
 * @param {{ temperature: number, maxTokens: number }} genConfig
 * @returns {Promise<{ original_cn: string, source: string, poetic_en: string } | null>}
 */
export async function chat(messages, systemPrompt, genConfig) {
  if (!config) return null;

  try {
    const res = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': config.apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: JSON.stringify({
        model: config.model,
        max_tokens: genConfig.maxTokens,
        temperature: genConfig.temperature,
        system: systemPrompt,
        messages,
      }),
    });

    if (!res.ok) {
      const errBody = await res.text();
      throw new Error(`Claude API ${res.status}: ${errBody.slice(0, 200)}`);
    }

    const data = await res.json();
    const text = data.content?.[0]?.text;
    if (!text) throw new Error('Claude: empty response');

    // Claude 可能返回带 markdown 代码块的 JSON，需要清理
    const jsonStr = text.replace(/^```json\s*\n?/, '').replace(/\n?```\s*$/, '');
    const parsed = JSON.parse(jsonStr);

    if (!parsed.original_cn || !parsed.source || !parsed.poetic_en) {
      throw new Error('Incomplete JSON from Claude');
    }

    return {
      original_cn: parsed.original_cn,
      source: parsed.source,
      poetic_en: parsed.poetic_en,
    };
  } catch (err) {
    console.error('  ⚡ Claude 调用失败:', err.message);
    return null;
  }
}
