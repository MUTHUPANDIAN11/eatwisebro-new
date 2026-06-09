import admin from 'firebase-admin';
import { readFileSync } from 'fs';
import { resolve, dirname } from 'path';
import { fileURLToPath } from 'url';

const PROJECT_ID = process.env.FIREBASE_PROJECT_ID || 'eatwiselybro-55a75';
const __dirname = dirname(fileURLToPath(import.meta.url));

/**
 * Initialize Firebase Admin SDK.
 *
 * Credential sources (in priority order):
 *   1. FIREBASE_SERVICE_ACCOUNT env var containing a service-account JSON string
 *   2. GOOGLE_APPLICATION_CREDENTIALS env var pointing to a credentials JSON file
 *   3. Local gcloud-adc.json (generated from Firebase CLI refresh token)
 *   4. Application Default Credentials (works on GCP / Cloud Run / Firebase hosting)
 */
function initAdmin() {
  if (admin.apps.length) return admin;

  // 1. Service account JSON from env
  const saJson = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (saJson) {
    try {
      const serviceAccount = JSON.parse(saJson);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        projectId: PROJECT_ID,
      });
      console.log('[firebase-admin] Initialised with FIREBASE_SERVICE_ACCOUNT env');
      return admin;
    } catch (e) {
      console.error('[firebase-admin] Failed to parse FIREBASE_SERVICE_ACCOUNT:', e.message);
    }
  }

  // 2. Local ADC file generated from Firebase CLI refresh token
  const adcPath = resolve(__dirname, '../../gcloud-adc.json');
  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    try {
      readFileSync(adcPath); // just check it exists
      process.env.GOOGLE_APPLICATION_CREDENTIALS = adcPath;
      console.log('[firebase-admin] Using local gcloud-adc.json');
    } catch {
      // file doesn't exist, skip
    }
  }

  // 3. applicationDefault() uses GOOGLE_APPLICATION_CREDENTIALS or metadata server
  try {
    admin.initializeApp({
      credential: admin.credential.applicationDefault(),
      projectId: PROJECT_ID,
    });
    console.log('[firebase-admin] Initialised with application default credentials');
  } catch (e) {
    console.error('[firebase-admin] No credentials available:', e.message);
  }

  return admin;
}

const firebaseAdmin = initAdmin();

export default firebaseAdmin;
