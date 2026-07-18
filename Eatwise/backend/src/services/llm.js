import axios from 'axios';
import dotenv from 'dotenv';

dotenv.config();

const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
const DEBUG_LLM = String(process.env.LLM_DEBUG || '').toLowerCase() === '1';

const callGemini = async (prompt, opts = {}, retries = 2) => {
  if (!GEMINI_API_KEY) throw new Error('Gemini API key not configured');

  const model       = opts.model       || 'gemini-2.5-flash';
  const maxTokens   = opts.maxTokens   ?? 4096;
  const temperature = typeof opts.temperature === 'number' ? opts.temperature : 0.0;

  const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;

  const body = {
    contents: [{ parts: [{ text: prompt }] }],
    generationConfig: { temperature, maxOutputTokens: maxTokens, topP: 0.9, topK: 40 }
  };

  try {
    const response = await axios.post(url, body, {
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': GEMINI_API_KEY
      },
      timeout: 30000
    });

    const text = response.data?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (text) return text;
    throw new Error('Unexpected Gemini response structure');

  } catch (e) {
    if (e?.response?.status === 429 && retries > 0) {
      const delay = (3 - retries) * 2000;
      console.warn(`[LLM] Gemini 429 - retrying in ${delay}ms... (${retries} retries left)`);
      await new Promise(res => setTimeout(res, delay));
      return callGemini(prompt, opts, retries - 1);
    }
    throw e;
  }
};

const callLLM = async (prompt, options = {}) => {
  const maxTokens   = options.maxTokens   ?? 1024;
  const temperature = options.temperature ?? 0;

  if (DEBUG_LLM) console.log('[LLM] Calling Gemini...');
  const result = await callGemini(prompt, { maxTokens, temperature, model: options.model });
  if (DEBUG_LLM) console.log('[LLM] Gemini response received');
  return result;
};

const getProviderStatus = () => ({
  gemini: GEMINI_API_KEY ? 'configured' : 'missing'
});

export { callLLM, callGemini, getProviderStatus };
export const LLM_PREFER = 'gemini';