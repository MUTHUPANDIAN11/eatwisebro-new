import functions from 'firebase-functions';
import app from '../src/app.js';

// Expose the Express app as a Firebase Cloud Function.
// Deploy with: firebase deploy --only functions

export const api = functions.https.onRequest(app);
