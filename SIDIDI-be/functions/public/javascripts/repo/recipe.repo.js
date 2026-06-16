const admin = require('firebase-admin');

const { getFirestore } = require('../config/firebase');

const COLLECTION = 'recipes';

function collection() {
  return getFirestore().collection(COLLECTION);
}

function mapDocument(snapshot) {
  if (!snapshot.exists) {
    return null;
  }

  return {
    id: snapshot.id,
    ...snapshot.data(),
  };
}

async function listActive() {
  const snapshot = await collection().where('isActive', '==', true).get();

  return snapshot.docs
    .map(mapDocument)
    .sort((left, right) => left.title.localeCompare(right.title));
}

async function findById(id) {
  return mapDocument(await collection().doc(id).get());
}

async function createRecipe(recipe) {
  const now = admin.firestore.FieldValue.serverTimestamp();
  const reference = collection().doc();

  await reference.set({
    ...recipe,
    isActive: true,
    createdAt: now,
    updatedAt: now,
  });

  return findById(reference.id);
}

async function updateRecipe(id, recipe) {
  await collection().doc(id).update({
    ...recipe,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return findById(id);
}

async function deactivateRecipe(id) {
  return updateRecipe(id, { isActive: false });
}

module.exports = {
  createRecipe,
  deactivateRecipe,
  findById,
  listActive,
  updateRecipe,
};
