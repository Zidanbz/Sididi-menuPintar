const admin = require('firebase-admin');

const { getFirestore } = require('../config/firebase');

async function listCollection(name) {
  const snapshot = await getFirestore().collection(name).get();
  return snapshot.docs.map((document) => ({ id: document.id, ...document.data() }));
}

async function saveCompliance(score) {
  const id = `${score.userId}_${score.periodStart}_${score.periodEnd}`;
  await getFirestore().collection('compliance_scores').doc(id).set({
    ...score,
    calculatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  return { id, ...score };
}

module.exports = {
  listCollection,
  saveCompliance,
};
