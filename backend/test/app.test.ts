import request from 'supertest';
import { buildTestApp, callOperation, operations } from './support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;
const server = () => request(fixture.app.getHttpServer());
const publicOperations = [
  'GET /health',
  'POST /auth/register',
  'POST /auth/login',
];

beforeAll(async () => {
  fixture = await buildTestApp();
});
afterAll(async () => {
  await fixture?.app.close();
});

test('health memakai kontrak sukses', async () => {
  await server()
    .get('/api/health')
    .expect(200, operations['GET /health'].response);
});

test('kegagalan DB tidak membocorkan detail koneksi', async () => {
  fixture.query.mockRejectedValueOnce(new Error('private detail'));
  const res = await server().get('/api/health').expect(503);
  expect(res.body.error.code).toBe('DATABASE_UNAVAILABLE');
  expect(res.text).not.toMatch(/private detail/);
});

test('JSON rusak menghasilkan error terstruktur', async () => {
  const res = await server()
    .post('/api/auth/register')
    .type('json')
    .send('{')
    .expect(422);
  expect(res.body.error.code).toBe('INVALID_INPUT');
});

test('JSON di atas batas 128 KiB menghasilkan error terstruktur', async () => {
  await server()
    .post('/api/auth/register')
    .send({ name: 'a'.repeat(128 * 1024) })
    .expect(413, {
      error: {
        code: 'PAYLOAD_TOO_LARGE',
        message: 'Ukuran data terlalu besar.',
      },
    });
});

test('Swagger memuat seluruh rute kontrak', async () => {
  await server().get('/api/docs').expect(200);
  const res = await server().get('/api/docs-json').expect(200);
  expect(
    Object.values(res.body.paths).flatMap((path) =>
      Object.keys(path as object),
    ),
  ).toHaveLength(17);
  for (const operation of Object.keys(operations)) {
    const [verb, path] = operation.split(' ');
    const url = '/api' + path.replace(':id', '{id}');
    const route = res.body.paths[url][verb.toLowerCase()];
    expect(route).toBeDefined();
    if (!publicOperations.includes(operation)) {
      expect(route.security).toEqual([{ bearer: [] }]);
    }
  }
});

test.each(
  Object.keys(operations).filter((op) => !publicOperations.includes(op)),
)(
  'private route rejects missing and invalid credentials: %s',
  async (operation) => {
    const denied = {
      error: { code: 'UNAUTHORIZED', message: 'Silakan masuk kembali.' },
    };
    await callOperation(fixture.app, operation).expect(401, denied);
    await callOperation(fixture.app, operation)
      .set('Authorization', 'Bearer invalid')
      .set('x-user-id', 'u1')
      .expect(401, denied);
  },
);
