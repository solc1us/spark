import { PrismaService } from '../../src/prisma/prisma.service';
import {
  buildTestApp,
  callOperation,
  expectPending,
} from '../support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;

const findFirst = jest.fn();
const updateMany = jest.fn();

const transactionClient = {
  parkingSession: { findFirst, updateMany },
};

const prismaMock = {
  parkingSession: { findFirst },
  $transaction: (
    callback: (client: typeof transactionClient) => Promise<unknown>,
  ) => callback(transactionClient),
};

beforeAll(async () => {
  fixture = await buildTestApp({
    userId: 'u1',
    override: (builder) => {
      builder.overrideProvider(PrismaService).useValue(prismaMock);
    },
  });
});

afterAll(async () => {
  await fixture?.app.close();
});

beforeEach(() => {
  findFirst.mockReset();
  updateMany.mockReset();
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

test('complete mengembalikan 404 jika sesi tidak ditemukan', async () => {
  findFirst.mockResolvedValue(null);

  await callOperation(
    fixture.app,
    'PATCH /sessions/s1/complete',
  ).expect(404, {
    error: {
      code: 'NOT_FOUND',
      message: 'Sesi parkir tidak ditemukan.',
    },
  });
});

test('reminder masih placeholder', async () => {
  await expectPending(
    fixture.app,
    'PATCH /sessions/:id/reminder',
  );
});