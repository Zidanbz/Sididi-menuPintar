require('dotenv').config();

const admin = require('firebase-admin');

const foods = require('../public/documents/seed-foods.json');
const { getFirestore } = require('../public/javascripts/config/firebase');

async function run() {
  const db = getFirestore();
  const snapshot = await db.collection('foods').get();
  const names = new Set(snapshot.docs.map((document) => document.data().name));
  const batch = db.batch();
  let created = 0;

  for (const food of foods) {
    if (names.has(food.name)) continue;
    const reference = db.collection('foods').doc();
    const now = admin.firestore.FieldValue.serverTimestamp();
    batch.set(reference, {
      ...food,
      isActive: true,
      createdBy: 'seed',
      updatedBy: 'seed',
      createdAt: now,
      updatedAt: now,
    });
    created += 1;
  }

  await batch.commit();
  console.log(`Seed selesai. ${created} makanan baru ditambahkan.`);
}

run().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
