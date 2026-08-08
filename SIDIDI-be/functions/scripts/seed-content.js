require('dotenv').config();

const admin = require('firebase-admin');
const crypto = require('crypto');
const path = require('path');

const content = require('../public/documents/seed-content.json');
const { getFirestore, initializeFirebase } = require('../public/javascripts/config/firebase');

const projectRoot = path.resolve(__dirname, '../../..');
const bucketName = 'sididi-menupintar.firebasestorage.app';

async function existingNames(db, collection, field) {
  const snapshot = await db.collection(collection).get();
  return new Set(snapshot.docs.map((document) => document.data()[field]));
}

async function uploadRecipeImage(bucket, fileName) {
  const objectPath = `recipes/seed-${fileName}`;
  const file = bucket.file(objectPath);
  const [exists] = await file.exists();
  let token;
  if (!exists) {
    token = crypto.randomUUID();
    await bucket.upload(
      path.join(projectRoot, 'SIDIDI-fe/assets/images/recipes', fileName),
      {
        destination: objectPath,
        metadata: {
          contentType: 'image/png',
          metadata: { firebaseStorageDownloadTokens: token },
        },
      },
    );
  } else {
    const [metadata] = await file.getMetadata();
    token = metadata.metadata?.firebaseStorageDownloadTokens || crypto.randomUUID();
    if (!metadata.metadata?.firebaseStorageDownloadTokens) {
      await file.setMetadata({ metadata: { firebaseStorageDownloadTokens: token } });
    }
  }
  return `https://firebasestorage.googleapis.com/v0/b/${bucketName}/o/${encodeURIComponent(objectPath)}?alt=media&token=${token}`;
}

async function createMissing(db, collection, field, items, transform = async (item) => item) {
  const names = await existingNames(db, collection, field);
  let created = 0;
  for (const item of items) {
    if (names.has(item[field])) continue;
    const now = admin.firestore.FieldValue.serverTimestamp();
    await db.collection(collection).add({
      ...(await transform(item)),
      createdBy: 'seed',
      updatedBy: 'seed',
      createdAt: now,
      updatedAt: now,
    });
    created += 1;
  }
  return created;
}

async function run() {
  initializeFirebase();
  const db = getFirestore();
  const bucket = admin.storage().bucket(bucketName);
  const counts = {};

  counts.foods = await createMissing(db, 'foods', 'name', content.foods, async (item) => ({
    ...item,
    isActive: true,
  }));
  counts.recipes = await createMissing(db, 'recipes', 'title', content.recipes, async (item) => {
    const { imageFile, ...recipe } = item;
    return { ...recipe, imageUrl: await uploadRecipeImage(bucket, imageFile), isActive: true };
  });
  counts.recommendations = await createMissing(
    db,
    'recommendations',
    'title',
    content.recommendations,
    async (item) => ({ ...item, isActive: true, validFrom: null, validTo: null }),
  );
  counts.educations = await createMissing(db, 'educations', 'title', content.educations, async (item) => ({
    ...item,
    imageUrl: null,
    isPublished: true,
    publishedAt: new Date(),
  }));

  console.log('Seed konten selesai:', counts);
}

run().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
