import axios from 'axios';

const base = 'http://localhost:3000';
const endpoints = [
  { method: 'get', url: '/health' },
  { method: 'get', url: '/food_fact' },
  { method: 'post', url: '/analyze', data: { test: true } },
  { method: 'post', url: '/compare', data: { food1: 'Pizza', food2: 'Salad' } },
  { method: 'get', url: '/daily_nutrition_ai' },
  { method: 'get', url: '/get_user_scans' },
  { method: 'get', url: '/get_highest_scores' }
];

(async () => {
  for (const ep of endpoints) {
    try {
      const resp = await axios({ method: ep.method, url: base + ep.url, data: ep.data, timeout: 30000 });
      console.log(ep.url, '->', resp.status);
    } catch (err) {
      console.error(ep.url, 'ERROR', err.response ? err.response.data : err.message);
    }
  }
})();
