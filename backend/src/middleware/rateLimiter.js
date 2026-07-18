  import rateLimit from 'express-rate-limit';

  const apiMax = Number(process.env.API_RATE_LIMIT) || 60;
  const globalMax = Number(process.env.GLOBAL_RATE_LIMIT) || 300;

  // When max is set to a very high number (999999+), rate limiting is effectively disabled.
  // This is useful for load testing where all VUs share one IP.
  const DISABLED = 999999;

  // Stricter limiter for authenticated/AI endpoints (default 60 req/min per IP)
  export const apiLimiter = apiMax >= DISABLED
    ? (req, res, next) => next()  // disabled — passthrough
    : rateLimit({
        windowMs: 60 * 1000,
        max: apiMax,
        standardHeaders: true,
        legacyHeaders: false,
        message: { status: 'error', message: 'Rate limit exceeded on this endpoint. Please slow down.' },
      });

  // Global limiter (default 300 req/min per IP)
  export const globalLimiter = rateLimit({
    windowMs: 60 * 1000,
    max: 100,
    validate: { xForwardedForHeader: false }, // ← this line fixes the error
    standardHeaders: true,
    legacyHeaders: false,
    message: { status: 'error', message: 'Too many requests, please try again later.' }
  });