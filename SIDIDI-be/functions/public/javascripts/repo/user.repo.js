const admin = require('firebase-admin');

const { getFirestore } = require('../config/firebase');

const COLLECTION = 'users';

function collection() {
  return getFirestore().collection(COLLECTION);
}

async function findByUid(uid) {
  const snapshot = await collection().doc(uid).get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    id: snapshot.id,
    ...snapshot.data(),
  };
}

async function listRespondents() {
  const snapshot = await collection().where('role', '==', 'responden').get();
  return snapshot.docs
    .map((document) => ({ id: document.id, ...document.data() }))
    .sort((left, right) => left.fullName.localeCompare(right.fullName));
}

async function createUser(user) {
  const now = admin.firestore.FieldValue.serverTimestamp();
  const payload = {
    uid: user.uid,
    role: user.role,
    fullName: user.fullName,
    email: user.email,
    phoneNumber: user.phoneNumber || null,
    age: null,
    heightCm: null,
    baselineWeightKg: null,
    baselineSystolic: null,
    baselineDiastolic: null,
    baselineCompleted: false,
    baselineCompletedAt: null,
    isActive: true,
    createdAt: now,
    updatedAt: now,
    lastLoginAt: now,
  };

  await collection().doc(user.uid).set(payload);

  return findByUid(user.uid);
}

async function updateLastLogin(uid) {
  await collection().doc(uid).update({
    lastLoginAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return findByUid(uid);
}

async function updateBaseline(uid, baseline) {
  const now = admin.firestore.FieldValue.serverTimestamp();
  await collection().doc(uid).update({
    age: baseline.age,
    heightCm: baseline.heightCm,
    baselineWeightKg: baseline.baselineWeightKg,
    baselineSystolic: baseline.baselineSystolic,
    baselineDiastolic: baseline.baselineDiastolic,
    baselineCompleted: true,
    baselineCompletedAt: now,
    updatedAt: now,
  });

  return findByUid(uid);
}

async function updateProfile(uid, profile) {
  await collection().doc(uid).update({
    ...profile,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return findByUid(uid);
}

async function updateAdminFields(uid, fields) {
  await collection().doc(uid).update({
    ...fields,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  return findByUid(uid);
}

module.exports = {
  createUser,
  findByUid,
  listRespondents,
  updateBaseline,
  updateProfile,
  updateAdminFields,
  updateLastLogin,
};
