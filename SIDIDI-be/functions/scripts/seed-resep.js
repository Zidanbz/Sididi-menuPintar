require('dotenv').config();

const admin = require('firebase-admin');
const crypto = require('crypto');
const path = require('path');

const foods = require('../public/documents/seed-food-composition.json');
const cycleRecipes = require('../public/documents/seed-cycle-recipes.json');
const docxRecipes = require('../public/documents/seed-docx-recipes.json');
const sevenDayRecommendations = require('../public/documents/seed-seven-day-recommendations.json');
const { getFirestore, initializeFirebase } = require('../public/javascripts/config/firebase');

const recipes = [...cycleRecipes, ...docxRecipes];

const projectRoot = path.resolve(__dirname, '../../..');
const bucketName =
  process.env.SIDIDI_FIREBASE_STORAGE_BUCKET ||
  process.env.FIREBASE_STORAGE_BUCKET ||
  'sididi-menupintar.firebasestorage.app';

async function existingValues(db, collection, field) {
  const snapshot = await db.collection(collection).get();
  return new Set(snapshot.docs.map((document) => document.data()[field]).filter(Boolean));
}

async function existingDocumentsByValue(db, collection, field) {
  const snapshot = await db.collection(collection).get();
  const documents = new Map();
  snapshot.docs.forEach((document) => {
    const value = document.data()[field];
    if (value) documents.set(value, document);
  });
  return documents;
}

async function commitInChunks(db, collection, field, items, transform = (item) => item) {
  const existing = await existingValues(db, collection, field);
  let batch = db.batch();
  let pending = 0;
  let created = 0;

  for (const item of items) {
    if (existing.has(item[field])) continue;

    const reference = db.collection(collection).doc();
    const now = admin.firestore.FieldValue.serverTimestamp();
    batch.set(reference, {
      ...transform(item),
      isActive: true,
      createdBy: 'seed:resep',
      updatedBy: 'seed:resep',
      createdAt: now,
      updatedAt: now,
    });
    pending += 1;
    created += 1;
    existing.add(item[field]);

    if (pending >= 450) {
      await batch.commit();
      batch = db.batch();
      pending = 0;
    }
  }

  if (pending > 0) {
    await batch.commit();
  }

  return created;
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
          contentType: contentTypeFor(fileName),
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

function contentTypeFor(fileName) {
  const extension = path.extname(fileName).toLowerCase();
  if (extension === '.jpg' || extension === '.jpeg') return 'image/jpeg';
  if (extension === '.webp') return 'image/webp';
  return 'image/png';
}

async function seedRecipes(db, bucket) {
  const existing = await existingDocumentsByValue(db, 'recipes', 'title');
  let created = 0;
  let updated = 0;

  for (const item of recipes) {
    const { imageFile, ...recipe } = item;
    const imageUrl = await uploadRecipeImage(bucket, imageFile);
    const existingRecipe = existing.get(item.title);
    const now = admin.firestore.FieldValue.serverTimestamp();

    if (existingRecipe) {
      const data = existingRecipe.data();
      const isSeededRecipe = [data.createdBy, data.updatedBy]
        .filter(Boolean)
        .some((value) => String(value).startsWith('seed'));

      if (isSeededRecipe && data.imageUrl !== imageUrl) {
        await existingRecipe.ref.update({
          imageUrl,
          updatedBy: 'seed:resep',
          updatedAt: now,
        });
        updated += 1;
      }
      continue;
    }

    await db.collection('recipes').add({
      ...recipe,
      imageUrl,
      isActive: true,
      createdBy: 'seed:resep',
      updatedBy: 'seed:resep',
      createdAt: now,
      updatedAt: now,
    });
    created += 1;
  }

  return { created, updated };
}

async function seedRecommendations(db) {
  return commitInChunks(
    db,
    'recommendations',
    'title',
    sevenDayRecommendations,
    (item) => ({
      ...item,
      validFrom: null,
      validTo: null,
    }),
  );
}

async function run() {
  initializeFirebase();
  const db = getFirestore();
  const bucket = admin.storage().bucket(bucketName);

  const counts = {};
  counts.foods = await commitInChunks(db, 'foods', 'name', foods);
  counts.recipes = await seedRecipes(db, bucket);
  counts.recommendations = await seedRecommendations(db);

  console.log('Seed resep selesai:', counts);
}

run().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
