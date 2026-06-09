import axios from 'axios';

(async () => {
  try {
    const resp = await axios.post(
      'https://api.groq.com/openai/v1/chat/completions',
      {
        model: 'groq/compound',
        messages: [{ role: 'user', content: 'Tell me a short Ayurveda food fact.' }],
        max_tokens: 50,
        temperature: 0.7
      },
      {
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${process.env.GROQ_API_KEY || '<your_groq_api_key>'}`
        },
        timeout: 30000
      }
    );

    console.log('status', resp.status);
    console.log(JSON.stringify(resp.data, null, 2));
  } catch (err) {
    if (err.response) {
      console.error('status', err.response.status);
      console.error(JSON.stringify(err.response.data, null, 2));
    } else {
      console.error(err.toString());
    }
  }
})();
