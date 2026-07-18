import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import swaggerUi from 'swagger-ui-express';
import dotenv from 'dotenv';
import routes from './routes.js';
import swaggerDocument from './swagger.js';
import { globalLimiter } from './middleware/rateLimiter.js';

dotenv.config();

const PORT = Number(process.env.PORT || 3000);

swaggerDocument.servers = [{ url: process.env.SWAGGER_SERVER_URL || `http://localhost:${PORT}` }];

const app = express();
app.set('trust proxy', 1);

app.use(helmet({ contentSecurityPolicy: false }));

const allowedOrigins = process.env.ALLOWED_ORIGINS
  ? process.env.ALLOWED_ORIGINS.split(',').map(o => o.trim())
  : null;

app.use(cors({
  origin: function (origin, callback) {
    // Allow requests with no origin (mobile apps, curl, Postman)
    if (!origin) return callback(null, true);

 const allowed = [
  /^http:\/\/localhost(:\d+)?$/,
  /^http:\/\/127\.0\.0\.1(:\d+)?$/,
  'https://eat-wise.onrender.com',
  'https://eatwise-0fge.onrender.com',        // ← your actual backend URL
  'https://eatwiselybro-backend.onrender.com',
  /^https:\/\/.*\.web\.app$/,                 // ← Firebase hosting
  /^https:\/\/.*\.firebaseapp\.com$/,         // ← Firebase hosting
];

    // Also allow any origins from .env ALLOWED_ORIGINS
    if (allowedOrigins) {
      allowedOrigins.forEach(o => allowed.push(o));
    }

    const isAllowed = allowed.some(pattern =>
      typeof pattern === 'string' ? pattern === origin : pattern.test(origin)
    );

    if (isAllowed) {
      callback(null, true);
    } else {
      console.warn(`[CORS] Blocked origin: ${origin}`);
      callback(new Error(`CORS policy: origin ${origin} not allowed`));
    }
  },
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: true,
}));

app.use(globalLimiter);
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true }));

app.get('/api-docs/swagger.json', (req, res) => {
  const hostUrl   = `${req.protocol}://${req.get('host')}`;
  const preferred = process.env.SWAGGER_SERVER_URL || process.env.RENDER_EXTERNAL_URL || 'https://eatwiselybro-backend.onrender.com';

  res.json({
    ...swaggerDocument,
    servers: [
      { url: preferred, description: 'Primary API server' },
      { url: hostUrl,   description: 'Detected request host' }
    ]
  });
});

app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(null, {
  swaggerOptions: { url: '/api-docs/swagger.json' }
}));

app.use('/', routes);

app.use((req, res) => {
  res.status(404).json({ status: 'error', message: 'Not found' });
});

app.use((err, req, res, _next) => {
  const statusCode  = err.statusCode || 500;
  const isProduction = process.env.NODE_ENV === 'production';
  console.error(`[ERROR] ${req.method} ${req.originalUrl}:`, err.message || err);
  res.status(statusCode).json({
    status:  'error',
    message: statusCode === 500 && isProduction
      ? 'Internal server error'
      : (err.message || 'Internal server error'),
  });
});

export default app;