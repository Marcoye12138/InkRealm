/**
 * Gemini Provider 适配器
 *
 * 使用 @google/generative-ai SDK
 * 无状态：每次 chat() 用完整 history 创建会话
 */

import { GoogleGenerativeAI } from '@google/generative-ai';

let genAI = null;
let model = null;

/**
 * 初始化 Gemini provider
 * @param {{ apiKey: string }} config
 * @returns {boolean}
 */
export function init(config) {
  try {
    genAI = new GoogleGenerativeAI(config.apiKey);
    model = genAI.getGenerativeModel({
      model: 'gemini-2.0-flash',
      generationConfig: {
        responseMimeType: 'application/json',
      },
    });
    console.log('  ✅ Gemini 2.0 Flash 已就绪');
    return true;
  } catch (err) {
    console.error('  ❌ Gemini 初始化失败:', err.message);
    genAI = null;
    model = null;
    return false;
  }
}

/**
 * @returns {boolean}
 */
export function isReady() {
  return model !== null;
}

/**
 * 发送对话请求
 * @param {Array<{ role: string, content: string }>} messages
 * @param {string} systemPrompt
 * @param {{ temperature: number, maxTokens: number }} genConfig
 * @returns {Promise<{ original_cn: string, source: string, poetic_en: string } | null>}
 */
export async function chat(messages, systemPrompt, genConfig) {
  if (!model) return null;

  try {
    // Gemini 用 systemInstruction + history + 最后一条 user message
    const history = messages.slice(0, -1).map(m => ({
      role: m.role === 'assistant' ? 'model' : 'user',
      parts: [{ text: m.content }],
    }));

    const lastMessage = messages[messages.length - 1];

    const chatSession = model.startChat({
      systemInstruction: { parts: [{ text: systemPrompt }] },
      history,
      generationConfig: {
        temperature: genConfig.temperature,
        maxOutputTokens: genConfig.maxTokens,
        responseMimeType: 'application/json',
      },
    });

    const result = await chatSession.sendMessage(lastMessage.content);
    const text = result.response.text();
    const parsed = JSON.parse(text);

    if (!parsed.original_cn || !parsed.source || !parsed.poetic_en) {
      throw new Error('Incomplete JSON from Gemini');
    }

    return {
      original_cn: parsed.original_cn,
      source: parsed.source,
      poetic_en: parsed.poetic_en,
    };
  } catch (err) {
    console.error('  ⚡ Gemini 调用失败:', err.message);
    return null;
  }
}
