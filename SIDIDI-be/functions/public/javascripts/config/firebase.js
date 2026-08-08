const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

function initializeFirebase() {
  if (admin.apps.length > 0) {
    return admin.app();
  }

  const credentialPath =
    process.env.SIDIDI_GOOGLE_APPLICATION_CREDENTIALS ||
    process.env.GOOGLE_APPLICATION_CREDENTIALS;
  const appConfig = {
    projectId:
      process.env.SIDIDI_FIREBASE_PROJECT_ID ||
      process.env.FIREBASE_PROJECT_ID ||
      process.env.GCLOUD_PROJECT ||
      process.env.GCP_PROJECT,
    storageBucket:
      process.env.SIDIDI_FIREBASE_STORAGE_BUCKET ||
      process.env.FIREBASE_STORAGE_BUCKET,
  };

  if (credentialPath && !process.env.K_SERVICE) {
    const resolvedCredentialPath = path.resolve(process.cwd(), credentialPath);

    if (fs.existsSync(resolvedCredentialPath)) {
      const serviceAccount = require(resolvedCredentialPath);
      appConfig.credential = admin.credential.cert(serviceAccount);
      appConfig.projectId = appConfig.projectId || serviceAccount.project_id;
    }
  }

  return admin.initializeApp(appConfig);
}

function getFirestore() {
  initializeFirebase();
  return admin.firestore();
}

function getStorageBucket() {
  initializeFirebase();
  return admin.storage().bucket();
}

module.exports = {
  getFirestore,
  getStorageBucket,
  initializeFirebase,
};
