import request from 'supertest';

import { PrismaService } from '../../src/prisma/prisma.service';
import { buildTestApp, expectPending } from '../support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;

beforeAll(async () => {
  fixture = await buildTestApp({
    userId: 'u1',
    override: b =>
      b.overrideProvider(PrismaService).useValue({
        user: {
          findUnique: jest.fn().mockResolvedValue({
            id: 'u1',
            name: 'Demo',
            email: 'demo@example.test'
          })
        }
      })
  });
});

afterAll(async () => {
  await fixture?.app.close();
});

test.each([
  'GET /vehicles',
  'POST /vehicles',
  'GET /vehicles/:id',
  'PATCH /vehicles/:id'
])('Phase 1 placeholder: %s', async operation => {
  await expectPending(fixture.app, operation);
});

test('profile uses verified identity', async () => {
  await request(fixture.app.getHttpServer())
    .get('/api/auth/me')
    .expect(200, {
      data: {
        id: 'u1',
        name: 'Demo',
        email: 'demo@example.test'
      }
    });
});