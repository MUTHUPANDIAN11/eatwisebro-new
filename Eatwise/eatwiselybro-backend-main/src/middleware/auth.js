import jwt from 'jsonwebtoken';
import axios from 'axios';

const PROJECT_ID = process.env.FIREBASE_PROJECT_ID || 'eatwiselybro-55a75';
const CERT_URL =
  'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com';

let cachedCerts = null;
let certsExpiry = 0;

/**
 * Fetches and caches Google's public certificates used to sign Firebase ID tokens.
 * Respects the Cache-Control max-age header from Google's response.
 */
async function getFirebaseCerts() {
  if (cachedCerts && Date.now() < certsExpiry) return cachedCerts;

  const { data, headers } = await axios.get(CERT_URL, { timeout: 10000 });

  const cacheControl = headers['cache-control'] || '';
  const maxAgeMatch = cacheControl.match(/max-age=(\d+)/);
  const maxAge = maxAgeMatch ? parseInt(maxAgeMatch[1], 10) : 3600;

  certsExpiry = Date.now() + maxAge * 1000;
  cachedCerts = data;
  return cachedCerts;
}

/**
 * Express middleware — verifies a Firebase ID token passed as:
 *   Authorization: Bearer <firebase-id-token>
 *
 * On success: attaches decoded payload to req.user and calls next().
 * On failure: responds 401 with a JSON error.
 */
export const requireAuth = async (req, res, next) => {
  const authHeader = req.headers['authorization'] || '';

  if (!authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      status: 'error',
      message: 'Unauthorized: Missing or malformed Authorization header. Expected: Bearer <firebase-id-token>'
    });
  }

  const token = authHeader.slice(7).trim();

  try {
    // Decode header to get the key ID (kid) without verifying yet
    const decoded = jwt.decode(token, { complete: true });
    if (!decoded || !decoded.header || !decoded.header.kid) {
      throw new Error('Token is missing key ID (kid) in header');
    }

    const certs = await getFirebaseCerts();
    const cert = certs[decoded.header.kid];

    if (!cert) {
      throw new Error('Token signed with unknown key — may be expired or not a Firebase ID token');
    }

    // Full verification: signature + iss + aud + exp
    const payload = jwt.verify(token, cert, {
      algorithms: ['RS256'],
      audience: PROJECT_ID,
      issuer: `https://securetoken.google.com/${PROJECT_ID}`
    });

    // Attach user info for downstream handlers
    req.user = {
      uid: payload.sub,
      email: payload.email || null,
      emailVerified: payload.email_verified || false,
      name: payload.name || null,
      payload
    };

    next();
  } catch (err) {
    return res.status(401).json({
      status: 'error',
      message: 'Unauthorized: Invalid or expired Firebase ID token',
      detail: err.message
    });
  }
};

/**
 * Middleware — allows only the admin account (admin@gmail.com) to proceed.
 * Must be used AFTER requireAuth so that req.user is populated.
 */
const ADMIN_EMAIL = 'admin@gmail.com';

export const requireAdmin = (req, res, next) => {
  if (!req.user || req.user.email !== ADMIN_EMAIL) {
    return res.status(403).json({
      status: 'error',
      message: 'Forbidden: Admin access only',
    });
  }
  next();
};
