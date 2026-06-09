import cluster from 'node:cluster';
import os from 'node:os';
import app from './app.js';


const PORT = Number(process.env.PORT || 3000);
const LOCAL_URL = `http://localhost:${PORT}`;
const LIVE_URL = process.env.SWAGGER_SERVER_URL || process.env.RENDER_EXTERNAL_URL;

// Use cluster mode to scale across CPU cores (handles 10K+ concurrent users).
// Set CLUSTER_WORKERS=1 or SINGLE_PROCESS=1 to disable clustering.
const SINGLE = process.env.SINGLE_PROCESS === '1';
const numWorkers = SINGLE ? 1 : Math.min(Number(process.env.CLUSTER_WORKERS) || os.cpus().length, 8);

if (!SINGLE && numWorkers > 1 && cluster.isPrimary) {
  console.log(`[cluster] Primary ${process.pid} — forking ${numWorkers} workers`);
  for (let i = 0; i < numWorkers; i++) cluster.fork();
  cluster.on('exit', (worker, code) => {
    console.log(`[cluster] Worker ${worker.process.pid} exited (code ${code}). Restarting...`);
    cluster.fork();
  });
} else {
  app.listen(PORT, () => {
    console.log(
      `Server running on ${LOCAL_URL}${LIVE_URL ? ` (live: ${LIVE_URL})` : ''} [pid ${process.pid}]`
    );
    console.log(
      `Swagger UI at ${LOCAL_URL}/api-docs${LIVE_URL ? ` (live: ${LIVE_URL}/api-docs)` : ''}`
    );
  });
}
