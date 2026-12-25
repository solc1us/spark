import 'dotenv/config';
import { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { Prisma } from '@prisma/client';
import request from 'supertest';
import {
  parkingSessionSelect,
  toParkingSessionResponse,
} from '../src/common/parking-session-response';
import { configureApp } from '../src/configure-app';
import { PrismaService } from '../src/prisma/prisma.service';

let app: NestExpressApplication;
let db: PrismaService;

beforeAll(async () => {
  const url = new URL(process.env.DATABASE_URL ?? '');
  if (!['localhost', '127.0.0.1', '[::1]'].includes(url.hostname)) {
    throw new Error('Local database only');
  }
  const { AppModule } = await import('../src/app.module');
  const module = await Test.createTestingModule({
    imports: [AppModule],
  }).compile();
  app = module.createNestApplication<NestExpressApplication>();
  configureApp(app);
  await app.init();
  db = app.get(PrismaService);
});

afterAll(async () => {
  await app?.close();
});

test('health checks a live database', async () => {
  await request(app.getHttpServer())
    .get('/api/health')
    .expect(200, { data: { database: 'ok' } });
});

test('seed has indoor and outdoor sessions, photos and an empty account', async () => {
  const sessions = await db.parkingSession.findMany({
    where: { id: { in: ['s1', 's2'] } },
    include: { photos: true },
    orderBy: { id: 'asc' },
  });
  expect(
    sessions.map((s) => [s.status, s.environment, s.photos.length]),
  ).toEqual([
    ['active', 'indoor', 2],
    ['completed', 'outdoor', 1],
  ]);
  const user = await db.user.findUniqueOrThrow({
    where: { id: 'u2' },
    include: { sessions: true },
  });
  expect(user.sessions).toHaveLength(0);
});

test('shared session projection maps seeded Prisma relations without private fields', async () => {
  const rows = await db.parkingSession.findMany({
    where: { userId: 'u1', id: { in: ['s1', 's2'] } },
    select: parkingSessionSelect,
    orderBy: { id: 'asc' },
  });
  const sessions = rows.map(toParkingSessionResponse);
  expect(
    sessions.map(({ placeName, status, tariff }) => [
      placeName,
      status,
      tariff.type,
    ]),
  ).toEqual([
    ['Mall Contoh', 'active', 'hourly'],
    ['Taman Contoh', 'completed', 'flat'],
  ]);
  expect(sessions[0].photos.map(({ kind }) => kind)).toEqual([
    'vehicle',
    'landmark',
  ]);
  expect(JSON.stringify(rows)).not.toMatch(/userId|storageKey|passwordHash/);
});

const sample: Prisma.ParkingSessionUncheckedCreateInput = {
  userId: 'u1',
  vehicleId: 'v1',
  cityId: 'c1',
  mode: 'free',
  environment: 'outdoor',
  latitude: -6,
  longitude: 107,
  locationSource: 'gps',
  tariffType: 'free',
};

const cases: [
  string,
  Partial<Prisma.ParkingSessionUncheckedCreateInput>,
  string,
][] = [
  ['duplicate active vehicle', {}, 'P2002'],
  [
    'vehicle belonging to another user',
    { userId: 'u2', vehicleId: 'v2' },
    'P2003',
  ],
  [
    'mall from another city',
    { vehicleId: 'v2', mode: 'structured', category: 'mall', placeId: 'm2' },
    'P2003',
  ],
];

test.each(cases)('%s', async (_name, changes, code) => {
  await expect(
    db.$transaction(async (tx) => {
      await tx.parkingSession.create({ data: { ...sample, ...changes } });
      throw new Error('Constraint missing. Roll back test row.');
    }),
  ).rejects.toMatchObject({ code });
});
