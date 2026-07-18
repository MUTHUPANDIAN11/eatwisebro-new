import admin from 'firebase-admin';
import { readFileSync } from 'fs';
import { resolve, dirname } from 'path';
import { fileURLToPath } from 'url';

const PROJECT_ID = process.env.FIREBASE_PROJECT_ID || 'eatwisely-b4936';
const __dirname  = dirname(fileURLToPath(import.meta.url));

function initAdmin() {
  if (admin.apps.length) return admin;

  const saJson = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (saJson) {
    try {
      const serviceAccount = JSON.parse(saJson);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        projectId:  PROJECT_ID,
      });
      console.log('[firebase-admin] Initialised with FIREBASE_SERVICE_ACCOUNT env');
      return admin;
    } catch (e) {
      console.error('[firebase-admin] Failed to parse FIREBASE_SERVICE_ACCOUNT:', e.message);
    }
  }

  const adcPath = resolve(__dirname, '../../gcloud-adc.json');
  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    try {
      readFileSync(adcPath);
      process.env.GOOGLE_APPLICATION_CREDENTIALS = adcPath;
      console.log('[firebase-admin] Using local gcloud-adc.json');
    } catch {
      // file doesn't exist, skip
    }
  }

  try {
    admin.initializeApp({
      credential: admin.credential.applicationDefault(),
      projectId:  PROJECT_ID,
    });
    console.log('[firebase-admin] Initialised with application default credentials');
  } catch (e) {
    console.error('[firebase-admin] No credentials available:', e.message);
  }

  return admin;
}

const firebaseAdmin = initAdmin();
export default firebaseAdmin;