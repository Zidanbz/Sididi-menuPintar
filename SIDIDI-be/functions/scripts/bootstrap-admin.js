require('dotenv').config();

const admin = require('firebase-admin');

const { getFirestore, initializeFirebase } = require('../public/javascripts/config/firebase');

async function run() {
  const email = process.argv[2];
  const fullName = process.argv[3] || 'Admin SIDIDI';
  const password = process.argv[4];
  if (!email) {
    throw new Error(
      'Gunakan: npm run bootstrap-admin -- email@admin.com "Nama Admin" [password-baru]',
    );
  }

  initializeFirebase();
  let authUser;
  try {
    authUser = await admin.auth().getUserByEmail(email);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
    if (!password) {
      throw new Error(
        `Akun ${email} belum ada di Firebase Authentication. ` +
          'Tambahkan password sebagai argumen terakhir untuk membuatnya.',
      );
    }
    if (password.length < 6) {
      throw new Error('Password admin baru minimal 6 karakter.');
    }
    authUser = await admin.auth().createUser({
      email,
      password,
      displayName: fullName,
      emailVerified: true,
    });
  }
  const now = admin.firestore.FieldValue.serverTimestamp();
  await getFirestore().collection('users').doc(authUser.uid).set(
    {
      uid: authUser.uid,
      role: 'admin',
      fullName,
      email,
      phoneNumber: authUser.phoneNumber || null,
      baselineCompleted: true,
      isActive: true,
      updatedAt: now,
      lastLoginAt: null,
      createdAt: now,
    },
    { merge: true },
  );
  console.log(`Admin ${email} siap digunakan.`);
}

run().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
