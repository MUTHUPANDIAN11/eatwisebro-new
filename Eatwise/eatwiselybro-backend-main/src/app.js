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

// When running in an environment like Firebase Functions, the public URL is not known in advance.
// We still set a default for local development.
swaggerDocument.servers = [{ url: process.env.SWAGGER_SERVER_URL || `http://localhost:${PORT}` }];

const app = express();
app.set('trust proxy', 1);

// ---------------------------------------------------------------------------
// Security middleware
// ---------------------------------------------------------------------------

// Helmet sets various HTTP security headers (XSS, clickjacking, MIME sniffing, etc.)
app.use(helmet({
  contentSecurityPolicy: false, // disabled for Swagger UI compatibility
}));

// CORS - restrict origins in production
const allowedOrigins = process.env.ALLOWED_ORIGINS
  ? (process.env.ALLOWED_ORIGINS === '*'
      ? '*'
      : process.env.ALLOWED_ORIGINS.split(',').map(o => o.trim()))
  : null;


app.use(cors({
  origin: allowedOrigins || '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  maxAge: 3600,
}));

// ← Add this line right after cors()
app.options('*', cors());

// Global rate limiter: 100 requests per minute per IP
app.use(globalLimiter);

app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true }));

// ---------------------------------------------------------------------------
// Swagger
// ---------------------------------------------------------------------------

// Provide a stable Swagger JSON endpoint used by the UI and external tooling.
app.get('/api-docs/swagger.json', (req, res) => {
  const hostUrl = `${req.protocol}://${req.get('host')}`;
  const preferred =
    process.env.SWAGGER_SERVER_URL ||
    process.env.RENDER_EXTERNAL_URL ||
    'https://eatwiselybro-backend.onrender.com';

  const servers = [
    {
      url: preferred,
      description: 'Primary API URL (set via SWAGGER_SERVER_URL, Render env var, or default live URL)'
    },
    {
      url: hostUrl,
      description: 'Detected request host (local or deployed)'
    }
  ];

  res.json({ ...swaggerDocument, servers });
});

// Serve Swagger UI using the JSON endpoint so server list stays up-to-date.
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(null, { swaggerOptions: { url: '/api-docs/swagger.json' } }));

// ---------------------------------------------------------------------------
// Routes
// ---------------------------------------------------------------------------

app.use('/', routes);

// 404 handler
app.use((req, res) => {
  res.status(404).json({ status: 'error', message: 'Not found' });
});

// Global error handler - catches unhandled errors from route handlers
app.use((err, req, res, _next) => {
  // Never leak stack traces or internal details to clients
  const statusCode = err.statusCode || 500;
  const isProduction = process.env.NODE_ENV === 'production';

  console.error(`[ERROR] ${req.method} ${req.originalUrl}:`, err.message || err);

  res.status(statusCode).json({
    status: 'error',
    message: statusCode === 500 && isProduction
      ? 'Internal server error'
      : (err.message || 'Internal server error'),
  });
});

export default app;
