const admin = require('firebase-admin');

const { getFirestore } = require('../config/firebase');

function collection(name) {
  return getFirestore().collection(name);
}

function mapDocument(snapshot) {
  return snapshot.exists ? { id: snapshot.id, ...snapshot.data() } : null;
}

async function listByUser(collectionName, userId, orderField, limit = 100) {
  const snapshot = await collection(collectionName)
    .where('userId', '==', userId)
    .orderBy(orderField, 'desc')
    .limit(limit)
    .get();
  return snapshot.docs.map(mapDocument);
}

async function create(collectionName, payload) {
  const reference = collection(collectionName).doc();
  const now = admin.firestore.FieldValue.serverTimestamp();
  await reference.set({ ...payload, createdAt: now, updatedAt: now });
  return mapDocument(await reference.get());
}

module.exports = {
  create,
  listByUser,
};
