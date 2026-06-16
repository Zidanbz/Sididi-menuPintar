const request = require('supertest');
const admin = require('firebase-admin');

const app = require('../app');
const { getFirestore } = require('../public/javascripts/config/firebase');

const projectId = process.env.GCLOUD_PROJECT || 'sididi-menupintar';
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST || '127.0.0.1:9099';
const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080';

async function clearEmulators() {
  await Promise.all([
    fetch(`http://${authHost}/emulator/v1/projects/${projectId}/accounts`, {
      method: 'DELETE',
    }),
    fetch(
      `http://${firestoreHost}/emulator/v1/projects/${projectId}/databases/(default)/documents`,
      { method: 'DELETE' },
    ),
  ]);
}

async function createFirebaseAccount(email) {
  const response = await fetch(
    `http://${authHost}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-api-key`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email,
        password: 'zxczxc',
        returnSecureToken: true,
      }),
    },
  );
  const account = await response.json();
  if (!response.ok) throw new Error(JSON.stringify(account));
  return account;
}

function authenticated(token) {
  return { Authorization: `Bearer ${token}` };
}

describe('SIDIDI Firebase Emulator integration', () => {
  let firstRespondent;
  let secondRespondent;
  let foodLogId;

  beforeAll(async () => {
    if (!process.env.FIREBASE_AUTH_EMULATOR_HOST || !process.env.FIRESTORE_EMULATOR_HOST) {
      throw new Error('Integration test wajib dijalankan melalui Firebase Emulator Suite');
    }
    await clearEmulators();
  });

  afterAll(async () => {
    await clearEmulators();
    await getFirestore().terminate();
    await Promise.all(admin.apps.map((firebaseApp) => firebaseApp.delete()));
  });

  test('registers two Firebase Auth users and respondent profiles', async () => {
    firstRespondent = await createFirebaseAccount('responden1@sididi.test');
    secondRespondent = await createFirebaseAccount('responden2@sididi.test');

    const firstResponse = await request(app)
      .post('/api/v1/auth/register')
      .set(authenticated(firstRespondent.idToken))
      .send({ fullName: 'Responden Satu' });
    const secondResponse = await request(app)
      .post('/api/v1/auth/register')
      .set(authenticated(secondRespondent.idToken))
      .send({ fullName: 'Responden Dua' });

    expect(firstResponse.status).toBe(201);
    expect(firstResponse.body.data.user.role).toBe('responden');
    expect(secondResponse.status).toBe(201);
  });

  test('persists baseline and owned food log in Firestore', async () => {
    const baseline = await request(app)
      .put('/api/v1/users/me/baseline')
      .set(authenticated(firstRespondent.idToken))
      .send({
        age: 45,
        heightCm: 155,
        baselineWeightKg: 62,
        baselineSystolic: 130,
        baselineDiastolic: 85,
      });
    expect(baseline.status).toBe(200);

    const log = await request(app)
      .post('/api/v1/daily-food-logs')
      .set(authenticated(firstRespondent.idToken))
      .send({
        logDate: '2026-06-06',
        recordedAt: '2026-06-06T08:00:00.000Z',
        mealCategory: 'sarapan',
        mealTitle: 'Pagi',
        foods: [
          {
            foodName: 'Nasi putih',
            servingLabel: '1 centong',
            portion: 1,
            caloriesKcal: 175,
            sodiumMg: 4,
            sugarGram: 0,
          },
        ],
      });
    expect(log.status).toBe(201);
    expect(log.body.data.log.totals.caloriesKcal).toBe(175);
    foodLogId = log.body.data.log.id;
  });

  test('prevents a respondent from editing another respondent data', async () => {
    const response = await request(app)
      .put(`/api/v1/daily-food-logs/${foodLogId}`)
      .set(authenticated(secondRespondent.idToken))
      .send({
        logDate: '2026-06-06',
        mealCategory: 'sarapan',
        foods: [
          {
            foodName: 'Makanan lain',
            servingLabel: '1 porsi',
            portion: 1,
            caloriesKcal: 100,
            sodiumMg: 10,
            sugarGram: 1,
          },
        ],
      });

    expect(response.status).toBe(403);
    expect(response.body.message).toBe('Akses tidak diizinkan');
  });

  test('enforces admin role and allows promoted admin operations', async () => {
    const forbidden = await request(app)
      .get('/api/v1/admin/dashboard-summary')
      .set(authenticated(firstRespondent.idToken));
    expect(forbidden.status).toBe(403);

    await getFirestore().collection('users').doc(firstRespondent.localId).update({
      role: 'admin',
    });

    const summary = await request(app)
      .get('/api/v1/admin/dashboard-summary')
      .set(authenticated(firstRespondent.idToken));
    expect(summary.status).toBe(200);
    expect(summary.body.data.summary.totalRespondents).toBe(1);

    const food = await request(app)
      .post('/api/v1/foods')
      .set(authenticated(firstRespondent.idToken))
      .send({
        name: 'Pisang rebus',
        category: 'buah',
        servingLabel: '1 buah',
        servingSize: 100,
        servingUnit: 'gram',
        caloriesKcal: 90,
        sodiumMg: 2,
        sugarGram: 12,
      });
    expect(food.status).toBe(201);
  });
});
