import axios from 'axios';
import dotenv from 'dotenv';

dotenv.config();

const key = process.env.GROQ_API_KEY;
if (!key) {
  console.error('GROQ_API_KEY required');
  process.exit(1);
}

const urls = [
  'https://api.groq.com/v1/outputs',
  'https://api.groq.com/v1beta/outputs',
  'https://api.groq.com/v1beta1/outputs',
  'https://api.groq.com/v2/outputs',
  'https://api.groq.com/v1/completions',
  'https://api.groq.com/v1beta/completions',
  'https://api.groq.com/v1beta1/completions',
  'https://api.groq.com/v2/completions',
  'https://api.groq.com/v1/llm',
  'https://api.groq.com/v1beta/llm',
  'https://api.groq.com/v1beta1/llm',
  'https://api.groq.com/v2/llm'
];

async function probe() {
  for (const url of urls) {
    try {
      const res = await axios.post(
        url,
        { model: 'groq-1.5', input: 'Hello world' },
        { headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' }, timeout: 10000 }
      );
      console.log('SUCCESS', url, res.status, res.data);
      break;
    } catch (err) {
      const status = err.response?.status;
      const data = err.response?.data;
      console.log('FAIL', url, status, data?.error?.message ?? err.message);
    }
  }
}

probe();
