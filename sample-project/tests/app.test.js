const request = require('supertest');
const app = require('../app/index');

describe('Health endpoint', () => {
  test('GET /health returns 200 with status ok', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('ok');
  });
});

describe('Auth — login', () => {
  test('POST /auth/login with missing body returns 400', async () => {
    const res = await request(app).post('/auth/login').send({});
    expect(res.statusCode).toBe(400);
  });

  test('POST /auth/login with wrong credentials returns 401', async () => {
    const res = await request(app)
      .post('/auth/login')
      .send({ username: 'nobody', password: 'wrongpass' });
    expect(res.statusCode).toBe(401);
  });

  test('POST /auth/login with valid credentials returns token', async () => {
    const res = await request(app)
      .post('/auth/login')
      .send({ username: 'user1', password: 'password123' });
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('token');
  });
});

describe('Payments', () => {
  test('POST /payments without auth returns 401', async () => {
    const res = await request(app)
      .post('/payments')
      .send({ amount: 100, currency: 'USD', recipient: 'alice@example.com' });
    expect(res.statusCode).toBe(401);
  });

  test('POST /payments with auth and valid body returns transaction', async () => {
    const loginRes = await request(app)
      .post('/auth/login')
      .send({ username: 'user1', password: 'password123' });
    const token = loginRes.body.token;

    const res = await request(app)
      .post('/payments')
      .set('Authorization', `Bearer ${token}`)
      .send({ amount: 100, currency: 'USD', recipient: 'alice@example.com' });

    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('transactionId');
    expect(res.body.status).toBe('pending');
  });

  test('POST /payments with invalid currency returns 400', async () => {
    const loginRes = await request(app)
      .post('/auth/login')
      .send({ username: 'user1', password: 'password123' });
    const token = loginRes.body.token;

    const res = await request(app)
      .post('/payments')
      .set('Authorization', `Bearer ${token}`)
      .send({ amount: 100, currency: 'XYZ', recipient: 'alice@example.com' });

    expect(res.statusCode).toBe(400);
  });
});
