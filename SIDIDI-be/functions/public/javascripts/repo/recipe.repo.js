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
    .sort(compareRecipes);
}

function compareRecipes(left, right) {
  const dayCompare = recipeDay(left).localeCompare(recipeDay(right), undefined, {
    numeric: true,
  });
  if (dayCompare !== 0) return dayCompare;

  const mealCompare = mealOrder(left).localeCompare(mealOrder(right), undefined, {
    numeric: true,
  });
  if (mealCompare !== 0) return mealCompare;

  return left.title.localeCompare(right.title);
}

function recipeDay(recipe) {
  return Number.isFinite(recipe.cycleDay) ? String(recipe.cycleDay).padStart(3, '0') : '999';
}

function mealOrder(recipe) {
  const label = String(recipe.cycleMeal || '').toLowerCase();
  if (label === 'pagi') return '00';
  if (label === 'selingan pagi') return '01';
  if (label === 'siang') return '02';
  if (label === 'selingan sore') return '03';
  if (label === 'malam') return '04';
  if (label === 'selingan malam') return '05';
  return '99';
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
