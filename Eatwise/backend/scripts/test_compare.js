import axios from 'axios';

async function runTest() {
  try {
    const resp = await axios.post(
      'http://localhost:3000/compare',
      { food1: 'Pizza', food2: 'Salad' },
      { headers: { 'Content-Type': 'application/json' } }
    );
    console.log('status', resp.status);
    console.log(JSON.stringify(resp.data, null, 2));
  } catch (err) {
    console.error('error', err.response ? err.response.data : err.message);
  }
}

runTest();
