// Quick test: hit /get_all_users as admin
const http = require('http');

const token = process.argv[2];
const opts = {
  hostname: 'localhost',
  port: 3001,
  path: '/get_all_users?maxResults=10',
  method: 'GET',
  headers: { Authorization: `Bearer ${token}` },
};

const req = http.request(opts, (r) => {
  let d = '';
  r.on('data', (c) => (d += c));
  r.on('end', () => {
    const body = JSON.parse(d);
    console.log('Status:', body.status);
    console.log('Total:', body.total);
    console.log('Has nextPageToken:', !!body.nextPageToken);
    if (body.users) {
      body.users.forEach((u) =>
        console.log(`  ${u.uid} | ${u.email || '(anon)'} | ${u.displayName || '(no name)'}`)
      );
    }
    if (body.message) console.log('Error:', body.message);
  });
});
req.end();
