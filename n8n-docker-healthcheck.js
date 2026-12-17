const http = require('http');
const port = Number(process.env.N8N_PORT || 5678);

const req = http.get({
  host: '127.0.0.1',
  port,
  path: '/healthz/readiness',
  timeout: 4000,
}, (res) => {
  res.resume();
  process.exit(res.statusCode === 200 ? 0 : 1);
});

req.on('error', () => process.exit(1));
req.on('timeout', () => {
  req.destroy();
  process.exit(1);
});