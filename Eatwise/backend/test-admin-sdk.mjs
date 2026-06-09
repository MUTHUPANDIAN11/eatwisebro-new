import admin from 'firebase-admin';

process.env.GOOGLE_APPLICATION_CREDENTIALS = './gcloud-adc.json';

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  projectId: 'eatwiselybro-55a75',
});

const result = await admin.auth().listUsers(5);
console.log('Total users found:', result.users.length);
result.users.forEach(u => {
  console.log(`  ${u.email} | ${u.displayName || '(no name)'} | ${u.uid}`);
});
process.exit(0);
