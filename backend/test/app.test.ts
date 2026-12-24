import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { configureApp } from '../src/configure-app';
import { RequireUserGuard } from '../src/modules/auth/require-user.guard';
import { PrismaService } from '../src/prisma/prisma.service';

const { operations } = JSON.parse(
  readFileSync(
    resolve(__dirname, '../../docs/contracts/examples.json'),
    'utf8',
  ),
) as { operations: Record<string, { response: object }> };

const query = jest.fn();
let app: NestExpressApplication;
let withIdentity: NestExpressApplication;

beforeAll(async () => {
  // ConfigModule requires a URL. Unit tests replace Prisma and never connect.
  process.env.DATABASE_URL ??= 'postgresql://unused@127.0.0.1/spark_unit';
  const { AppModule } = await import('../src/app.module');
  for (const authenticated of [false, true]) {
    const builder = Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PrismaService)
      .useValue({ $queryRaw: query });
    if (authenticated) {
      builder.overrideProvider(RequireUserGuard).useValue({
        canActivate: () => true,
      });
    }
    const module = await builder.compile();
    const instance = module.createNestApplication<NestExpressApplication>();
    configureApp(instance);
    await instance.init();
    if (authenticated) withIdentity = instance;
    else app = instance;
  }
});

beforeEach(() => {
  query.mockReset().mockResolvedValue([{ ok: 1 }]);
});

afterAll(async () => {
  await app?.close();
  await withIdentity?.close();
});

test('health memakai kontrak sukses', async () => {
  await request(app.getHttpServer())
    .get('/api/health')
    .expect(200, operations['GET /health'].response);
});

test('kegagalan DB tidak membocorkan detail koneksi', async () => {
  query.mockRejectedValueOnce(new Error('private detail'));
  const res = await request(app.getHttpServer()).get('/api/health').expect(503);
  expect(res.body.error.code).toBe('DATABASE_UNAVAILABLE');
  expect(res.text).not.toMatch(/private detail/);
});

test('JSON rusak menghasilkan error terstruktur', async () => {
  const res = await request(app.getHttpServer())
    .post('/api/auth/register')
    .type('json')
    .send('{')
    .expect(422);
  expect(res.body.error.code).toBe('INVALID_INPUT');
});

test('JSON di atas batas 128 KiB menghasilkan error terstruktur', async () => {
  await request(app.getHttpServer())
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
  await request(app.getHttpServer()).get('/api/docs').expect(200);
  const res = await request(app.getHttpServer())
    .get('/api/docs-json')
    .expect(200);
  for (const operation of Object.keys(operations)) {
    const [verb, path] = operation.split(' ');
    const url = '/api' + path.replace(':id', '{id}');
    const route = res.body.paths[url][verb.toLowerCase()];
    expect(route).toBeDefined();
    if (!['/health', '/auth/register', '/auth/login'].includes(path)) {
      expect(route.security).toEqual([{ bearer: [] }]);
    }
  }
});

// Replace the pending assertions together with feature tests, one endpoint at a time.
const implemented = new Set(['GET /health']);
for (const operation of Object.keys(operations)) {
  if (operation === 'GET /health') continue;
  test(`route tersedia dan akses awal dibatasi: ${operation}`, async () => {
    const [verb, path] = operation.split(' ');
    const endpoint = '/api' + path.replace(':id', 's1');
    const method = verb.toLowerCase() as 'get' | 'post' | 'patch';
    const call = (target: NestExpressApplication) =>
      request(target.getHttpServer())[method](endpoint);
    if (!['/auth/login', '/auth/register'].includes(path)) {
      await call(app)
        .set('Authorization', 'Bearer invalid')
        .set('x-user-id', 'u1')
        .expect(401, {
          error: { code: 'UNAUTHORIZED', message: 'Silakan masuk kembali.' },
        });
    }
    if (implemented.has(operation)) return;
    const res = await call(withIdentity).expect(501);
    expect(res.body.error.code).toBe('NOT_IMPLEMENTED');
  });
}
