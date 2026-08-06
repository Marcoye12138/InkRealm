/**
 * OpenAI-compatible Provider 适配器
 *
 * 支持 OpenAI 和 Grok (xAI)，通过不同 baseUrl 区分
 * 使用 Node 22 原生 fetch，无需额外依赖
 */

let config = null;

/**
 * 初始化 provider
 * @param {{ apiKey: string, baseUrl: string, model: string, name: string }} cfg
 * @returns {boolean}
 */
export function init(cfg) {
  config = cfg;
  console.log(`  ✅ ${cfg.name} (${cfg.model}) 已就绪`);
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
    const apiMessages = [
      { role: 'system', content: systemPrompt },
      ...messages,
    ];

    const body = {
      model: config.model,
      messages: apiMessages,
      max_completion_tokens: genConfig.maxTokens,
      response_format: { type: 'json_object' },
    };
    // Some models (e.g. gpt-5-mini) only support default temperature
    if (config.temperature !== undefined) {
      body.temperature = config.temperature;
    } else {
      body.temperature = genConfig.temperature;
    }

    let res = await fetch(`${config.baseUrl}/chat/completions`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${config.apiKey}`,
      },
      body: JSON.stringify(body),
    });

    // Retry without temperature if model doesn't support it
    if (!res.ok) {
      const errBody = await res.text();
      if (res.status === 400 && errBody.includes('temperature')) {
        delete body.temperature;
        res = await fetch(`${config.baseUrl}/chat/completions`, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${config.apiKey}`,
          },
          body: JSON.stringify(body),
        });
        if (!res.ok) {
          const errBody2 = await res.text();
          throw new Error(`${config.name} API ${res.status}: ${errBody2.slice(0, 200)}`);
        }
      } else {
        throw new Error(`${config.name} API ${res.status}: ${errBody.slice(0, 200)}`);
      }
    }

    const data = await res.json();
    const text = data.choices?.[0]?.message?.content;
    if (!text) {
      const debug = JSON.stringify(data).slice(0, 500);
      throw new Error(`${config.name}: empty response — ${debug}`);
    }

    const parsed = JSON.parse(text);

    if (!parsed.original_cn || !parsed.source || !parsed.poetic_en) {
      throw new Error(`Incomplete JSON from ${config.name}`);
    }

    return {
      original_cn: parsed.original_cn,
      source: parsed.source,
      poetic_en: parsed.poetic_en,
    };
  } catch (err) {
    console.error(`  ⚡ ${config?.name || 'OpenAI'} 调用失败:`, err.message);
    return null;
  }
}
