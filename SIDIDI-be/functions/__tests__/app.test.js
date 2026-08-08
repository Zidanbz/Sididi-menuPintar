const request = require('supertest');

const app = require('../app');

describe('SIDIDI backend routes', () => {
  test('GET /api/v1/health returns success response', async () => {
    const response = await request(app).get('/api/v1/health');

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      success: true,
      message: 'Backend SIDIDI aktif',
      data: {
        service: 'sididi-be',
        status: 'ok',
      },
    });
  });

  test('GET /api/v1/auth/me requires Firebase token', async () => {
    const response = await request(app).get('/api/v1/auth/me');

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      success: false,
      message: 'Token autentikasi wajib dikirim',
    });
  });

  test('POST /api/v1/auth/login requires Firebase token', async () => {
    const response = await request(app).post('/api/v1/auth/login');

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      success: false,
      message: 'Token autentikasi wajib dikirim',
    });
  });

  test('PUT /api/v1/users/me/baseline requires Firebase token', async () => {
    const response = await request(app).put('/api/v1/users/me/baseline').send({
      age: 45,
      heightCm: 155,
      baselineWeightKg: 62,
      baselineSystolic: 130,
      baselineDiastolic: 85,
    });

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      success: false,
      message: 'Token autentikasi wajib dikirim',
    });
  });

  test('PUT /api/v1/users/me/profile requires Firebase token', async () => {
    const response = await request(app).put('/api/v1/users/me/profile').send({
      fullName: 'Sari Aminah',
      age: 45,
      heightCm: 155,
    });

    expect(response.status).toBe(401);
    expect(response.body.message).toBe('Token autentikasi wajib dikirim');
  });

  test('POST /api/v1/recipes requires Firebase token', async () => {
    const response = await request(app).post('/api/v1/recipes').send({});

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      success: false,
      message: 'Token autentikasi wajib dikirim',
    });
  });

  test('PUT /api/v1/recipes/:id requires Firebase token', async () => {
    const response = await request(app).put('/api/v1/recipes/example').send({});

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      success: false,
      message: 'Token autentikasi wajib dikirim',
    });
  });

  test('DELETE /api/v1/recipes/:id requires Firebase token', async () => {
    const response = await request(app).delete('/api/v1/recipes/example');

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      success: false,
      message: 'Token autentikasi wajib dikirim',
    });
  });

  test.each([
    ['get', '/api/v1/daily-food-logs'],
    ['post', '/api/v1/daily-food-logs'],
    ['post', '/api/v1/daily-food-logs/detect-photo'],
    ['get', '/api/v1/blood-pressures'],
    ['post', '/api/v1/blood-pressures'],
    ['get', '/api/v1/weight-logs'],
    ['post', '/api/v1/weight-logs'],
    ['get', '/api/v1/admin/dashboard-summary'],
    ['get', '/api/v1/admin/statistics'],
    ['post', '/api/v1/admin/compliance/recalculate'],
    ['get', '/api/v1/admin/activities'],
    ['get', '/api/v1/admin/export'],
    ['post', '/api/v1/admin/uploads/signed-url'],
    ['post', '/api/v1/foods'],
    ['post', '/api/v1/recommendations'],
    ['post', '/api/v1/educations'],
    ['get', '/api/v1/users/me/home-summary'],
  ])('%s %s requires Firebase token', async (method, path) => {
    const response = await request(app)[method](path);

    expect(response.status).toBe(401);
    expect(response.body.message).toBe('Token autentikasi wajib dikirim');
  });

  test('invalid JSON returns a structured client error', async () => {
    const response = await request(app)
      .post('/api/v1/auth/login')
      .set('Content-Type', 'application/json')
      .send('{"invalid"');

    expect(response.status).toBe(400);
    expect(response.body.message).toBe('Format JSON tidak valid');
    expect(response.headers['x-request-id']).toBeTruthy();
  });

  test('unknown endpoint includes request id', async () => {
    const response = await request(app).get('/api/v1/not-found');

    expect(response.status).toBe(404);
    expect(response.body.message).toBe('Endpoint tidak ditemukan');
    expect(response.headers['x-request-id']).toBeTruthy();
  });
});
