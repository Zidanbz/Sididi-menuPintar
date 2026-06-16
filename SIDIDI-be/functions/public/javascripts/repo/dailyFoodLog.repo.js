const admin = require('firebase-admin');

const { getFirestore } = require('../config/firebase');

const COLLECTION = 'daily_food_logs';

function collection() {
  return getFirestore().collection(COLLECTION);
}

function mapDocument(snapshot) {
  return snapshot.exists ? { id: snapshot.id, ...snapshot.data() } : null;
}

async function listByUser(userId, logDate) {
  let query = collection().where('userId', '==', userId);

  if (logDate) {
    query = query.where('logDate', '==', logDate);
  }

  const snapshot = await query.get();
  return snapshot.docs
    .map(mapDocument)
    .sort((left, right) => right.recordedAt.localeCompare(left.recordedAt));
}

async function findById(id) {
  return mapDocument(await collection().doc(id).get());
}

async function create(payload) {
  const reference = collection().doc();
  const now = admin.firestore.FieldValue.serverTimestamp();
  await reference.set({ ...payload, createdAt: now, updatedAt: now });
  return findById(reference.id);
}

async function update(id, payload) {
  await collection().doc(id).update({
    ...payload,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  return findById(id);
}

async function remove(id) {
  await collection().doc(id).delete();
}

module.exports = {
  create,
  findById,
  listByUser,
  remove,
  update,
};
