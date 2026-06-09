import express from 'express';
import axios from 'axios';
import { getFoodFact } from './services/facts.js';
import { analyzeCompatibility } from './services/viruddha.js';
import { getProviderStatus } from './services/llm.js';
import { requireAuth, requireAdmin } from './middleware/auth.js';
import { apiLimiter } from './middleware/rateLimiter.js';
import firebaseAdmin from './services/firebaseAdmin.js';


const FIREBASE_API_KEY = process.env.FIREBASE_API_KEY || '';
const IDENTITY_URL = 'https://identitytoolkit.googleapis.com/v1/accounts';
const PROJECT_ID = process.env.FIREBASE_PROJECT_ID || 'eatwiselybro-55a75';

const router = express.Router();

// ---------------------------------------------------------------------------
// Input sanitisation helper
// ---------------------------------------------------------------------------
const sanitizeString = (val, maxLen = 200) => {
  if (typeof val !== 'string') return '';
  // Strip control chars and trim to maxLen
  return val.replace(/[\x00-\x1F\x7F]/g, '').trim().slice(0, maxLen);
};

router.get('/', (req, res) => {
  res.status(200).json({
    status: 'success',
    message: 'EatWisely Backend is running. Visit /api-docs for Swagger UI.',
    docs: '/api-docs'
  });
});

router.options('*', (req, res) => {
  res.sendStatus(204);
});

/**
 * @openapi
 * /health:
 *   get:
 *     summary: Health check endpoint
 *     description: Returns service status and configured API providers.
 *     responses:
 *       200:
 *         description: Service is healthy
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                 message:
 *                   type: string
 *                 timestamp:
 *                   type: string
 *                 version:
 *                   type: string
 *                 project:
 *                   type: string
 *                 apis:
 *                   type: object
 *                 features:
 *                   type: object
 */
router.get('/health', (req, res) => {
  const status = {
    status: 'healthy',
    message: 'EatWisely Backend is running!',
    timestamp: new Date().toISOString(),
    version: '2.0.0',
    project: 'eatwiselybro-55a75',
    apis: getProviderStatus(),
    features: {
      allergen_detection: 'Real-time allergy warnings',
      daily_nutrition_ai: 'Daily personalized recommendations',
      food_compatibility: 'Ayurvedic Viruddha Ahara analysis',
      quality_scoring: 'WHO/FAO nutritional standards',
      user_management: 'Secure authentication system'
    }
  };
  res.status(200).json(status);
});

/**
 * @openapi
 * /food_fact:
 *   get:
 *     summary: Generate a short food fact
 *     description: Returns a short food/Ayurveda fact using an LLM with safe fallback.
 *     responses:
 *       200:
 *         description: Food fact returned
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                 fact:
 *                   type: string
 *                 source:
 *                   type: string
 *                 timestamp:
 *                   type: string
 */
router.get('/food_fact', requireAuth, apiLimiter, async (req, res, next) => {
  try {
    const { fact, source } = await getFoodFact();
    res.status(200).json({ status: 'success', fact, source, timestamp: new Date().toISOString() });
  } catch (err) {
    const fallback = 'Warm water with lemon in the morning helps kickstart digestion.';
    res.status(200).json({ status: 'success', fact: fallback, source: 'fallback', message: err.message });
  }
});

/**
 * @openapi
 * /compare:
 *   post:
 *     summary: Compare two foods for Ayurvedic compatibility
 *     description: Performs a Viruddha Ahara compatibility check, including classical rule checks and optional AI reasoning.
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               food1:
 *                 type: string
 *               food2:
 *                 type: string
 *               user_dosha:
 *                 type: string
 *                 description: 'Optional dosha (vata, pitta, kapha) for personalization'
 *               context:
 *                 type: string
 *                 description: 'Optional context such as "night" for time-based rules'
 *             required:
 *               - food1
 *               - food2
 *     responses:
 *       200:
 *         description: Compatibility analysis result
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 */
router.post('/compare', requireAuth, apiLimiter, async (req, res, next) => {
  const data = req.body || {};
  const food1 = sanitizeString(data.food1);
  const food2 = sanitizeString(data.food2);
  const user_dosha = sanitizeString(data.user_dosha, 20).toLowerCase();
  const context = sanitizeString(data.context, 50).toLowerCase();

  if (!food1 || !food2) {
    return res.status(400).json({ status: 'error', message: 'Both food1 and food2 are required' });
  }

  try {
    const result = await analyzeCompatibility(food1, food2, user_dosha, context);
    res.status(200).json(result);
  } catch (err) {
    next(err);
  }
});

// ---------------------------------------------------------------------------
// GET /get_all_users — list all Firebase users (admin-only)
// Uses Firebase Admin SDK to list all auth users.
// ---------------------------------------------------------------------------

/**
 * @openapi
 * /get_all_users:
 *   get:
 *     summary: Get all registered users
 *     description: Returns a paginated list of all Firebase Auth users with their details. Admin only (admin@gmail.com).
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: query
 *         name: maxResults
 *         schema:
 *           type: integer
 *           default: 100
 *           maximum: 500
 *         description: Max users to return (1-500)
 *       - in: query
 *         name: nextPageToken
 *         schema:
 *           type: string
 *         description: Pagination token from a previous response
 *     responses:
 *       200:
 *         description: List of users
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - admin access only
 */
// In-memory cache for get_all_users (avoids hammering Firebase under load)
let _usersCache = null;
let _usersCacheExpiry = 0;
const USERS_CACHE_TTL = 30_000; // 30 seconds

router.get('/get_all_users', requireAuth, requireAdmin, apiLimiter, async (req, res, next) => {
  const maxResults = Math.min(Math.max(Number(req.query.maxResults) || 100, 1), 500);
  const nextPageToken = sanitizeString(req.query.nextPageToken || '', 600);
  const cacheKey = `${maxResults}:${nextPageToken}`;

  // Return cached result if fresh
  if (_usersCache && _usersCache.key === cacheKey && Date.now() < _usersCacheExpiry) {
    return res.status(200).json(_usersCache.data);
  }

  try {
    // Use Firebase Admin SDK to list all users
    const listResult = await firebaseAdmin.auth().listUsers(maxResults, nextPageToken || undefined);

    const users = listResult.users.map(u => ({
      uid: u.uid,
      email: u.email || null,
      displayName: u.displayName || null,
      photoUrl: u.photoURL || null,
      emailVerified: u.emailVerified || false,
      disabled: u.disabled || false,
      createdAt: u.metadata.creationTime || null,
      lastLoginAt: u.metadata.lastSignInTime || null,
    }));

    const result = {
      status: 'success',
      total: users.length,
      users,
      nextPageToken: listResult.pageToken || null,
    };

    // Cache the result
    _usersCache = { key: cacheKey, data: result };
    _usersCacheExpiry = Date.now() + USERS_CACHE_TTL;

    res.status(200).json(result);
  } catch (err) {
    console.error('[get_all_users] Admin SDK error:', err.message);
    res.status(500).json({
      status: 'error',
      message: 'Failed to fetch users. Ensure Firebase Admin SDK is configured with a service account.',
      detail: err.message,
    });
  }
});

// ---------------------------------------------------------------------------
// Auth endpoints (proxy to Firebase Identity Toolkit REST API)
// ---------------------------------------------------------------------------

/**
 * POST /auth/signup — create a new Firebase user
 * Body: { email, password, displayName? }
 */
router.post('/auth/signup', apiLimiter, async (req, res, next) => {
  const { email, password, displayName } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ status: 'error', message: 'email and password are required' });
  }
  try {
    const { data } = await axios.post(`${IDENTITY_URL}:signUp?key=${FIREBASE_API_KEY}`, {
      email, password, displayName: displayName || '', returnSecureToken: true
    });
    res.status(201).json({
      status: 'success',
      message: 'Account created',
      uid: data.localId,
      email: data.email,
      idToken: data.idToken,
      refreshToken: data.refreshToken,
      expiresIn: data.expiresIn
    });
  } catch (err) {
    const fbErr = err.response?.data?.error;
    res.status(fbErr?.code || 500).json({
      status: 'error',
      message: fbErr?.message || 'Signup failed',
    });
  }
});

/**
 * POST /auth/login — sign in with email & password
 * Body: { email, password }
 */
router.post('/auth/login', apiLimiter, async (req, res, next) => {
  const { email, password } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ status: 'error', message: 'email and password are required' });
  }
  try {
    const { data } = await axios.post(`${IDENTITY_URL}:signInWithPassword?key=${FIREBASE_API_KEY}`, {
      email, password, returnSecureToken: true
    });
    res.status(200).json({
      status: 'success',
      message: 'Login successful',
      uid: data.localId,
      email: data.email,
      displayName: data.displayName || '',
      idToken: data.idToken,
      refreshToken: data.refreshToken,
      expiresIn: data.expiresIn
    });
  } catch (err) {
    const fbErr = err.response?.data?.error;
    res.status(fbErr?.code === 400 ? 401 : (fbErr?.code || 500)).json({
      status: 'error',
      message: fbErr?.message || 'Login failed',
    });
  }
});

/**
 * POST /auth/logout — stateless logout acknowledgement.
 * Requires valid token to confirm the user is authentic.
 */
router.post('/auth/logout', requireAuth, (req, res) => {
  res.status(200).json({
    status: 'success',
    message: 'Logged out successfully',
    uid: req.user.uid
  });
});

/**
 * GET /auth/profile — return profile data from the Firebase token
 */
router.get('/auth/profile', requireAuth, apiLimiter, (req, res) => {
  res.status(200).json({
    status: 'success',
    uid: req.user.uid,
    email: req.user.email,
    emailVerified: req.user.emailVerified,
    displayName: req.user.name || '',
  });
});

/**
 * PUT /auth/profile — update display name via Firebase REST API
 * Body: { displayName }
 */
router.put('/auth/profile', requireAuth, apiLimiter, async (req, res, next) => {
  const { displayName } = req.body || {};
  if (!displayName) {
    return res.status(400).json({ status: 'error', message: 'displayName is required' });
  }
  const token = (req.headers['authorization'] || '').slice(7).trim();
  try {
    const { data } = await axios.post(`${IDENTITY_URL}:update?key=${FIREBASE_API_KEY}`, {
      idToken: token, displayName, returnSecureToken: false
    });
    res.status(200).json({
      status: 'success',
      message: 'Profile updated',
      uid: data.localId,
      email: data.email,
      displayName: data.displayName
    });
  } catch (err) {
    const fbErr = err.response?.data?.error;
    res.status(fbErr?.code || 500).json({
      status: 'error',
      message: fbErr?.message || 'Profile update failed',
    });
  }
});

/**
 * DELETE /auth/account — delete the authenticated user's account
 */
router.delete('/auth/account', requireAuth, async (req, res, next) => {
  const token = (req.headers['authorization'] || '').slice(7).trim();
  try {
    await axios.post(`${IDENTITY_URL}:delete?key=${FIREBASE_API_KEY}`, { idToken: token });
    res.status(200).json({ status: 'success', message: 'Account deleted' });
  } catch (err) {
    const fbErr = err.response?.data?.error;
    res.status(fbErr?.code || 500).json({
      status: 'error',
      message: fbErr?.message || 'Account deletion failed',
    });
  }
});

export default router;
