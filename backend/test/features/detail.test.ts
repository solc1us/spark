import { PrismaService } from '../../src/prisma/prisma.service';
import {
  buildTestApp,
  callOperation,
  expectPending,
} from '../support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;
const findFirst = jest.fn();

beforeAll(async () => {
  fixture = await buildTestApp({
    userId: 'u1',
    override: (builder) => {
      builder.overrideProvider(PrismaService).useValue({
        parkingSession: { findFirst },
      });
    },
  });
});

afterAll(async () => {
  await fixture?.app.close();
});

beforeEach(() => {
  findFirst.mockReset();
});

test('GET detail mengembalikan 404 jika sesi tidak ditemukan', async () => {
  findFirst.mockResolvedValue(null);

  await callOperation(fixture.app, 'GET /sessions/s1').expect(404, {
    error: {
      code: 'NOT_FOUND',
      message: 'Sesi parkir tidak ditemukan.',
    },
  });
});

test.each([
  'PATCH /sessions/:id/reminder',
  'PATCH /sessions/:id/complete',
])('endpoint yang belum dibuat masih placeholder: %s', async (operation) => {
  await expectPending(fixture.app, operation);
});