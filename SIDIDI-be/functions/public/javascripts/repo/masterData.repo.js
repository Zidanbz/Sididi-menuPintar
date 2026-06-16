const admin = require('firebase-admin');

const { getFirestore } = require('../config/firebase');

function collection(name) {
  return getFirestore().collection(name);
}

function mapDocument(snapshot) {
  return snapshot.exists ? { id: snapshot.id, ...snapshot.data() } : null;
}

async function list(name, activeField, activeValue = true) {
  const snapshot = await collection(name).where(activeField, '==', activeValue).get();
  return snapshot.docs.map(mapDocument);
}

async function findById(name, id) {
  return mapDocument(await collection(name).doc(id).get());
}

async function create(name, payload) {
  const reference = collection(name).doc();
  const now = admin.firestore.FieldValue.serverTimestamp();
  await reference.set({ ...payload, createdAt: now, updatedAt: now });
  return findById(name, reference.id);
}

async function update(name, id, payload) {
  await collection(name).doc(id).update({
    ...payload,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  return findById(name, id);
}

module.exports = {
  create,
  findById,
  list,
  update,
};
