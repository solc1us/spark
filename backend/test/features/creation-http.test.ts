import { Logger } from '@nestjs/common';
import type { TestingModuleBuilder } from '@nestjs/testing';
import request from 'supertest';
import {
  toParkingSessionResponse,
  type ParkingSessionRow,
} from '../../src/common/parking-session-response';
import { PhotoStorage } from '../../src/modules/media/storage';
import { PrismaService } from '../../src/prisma/prisma.service';
import { buildTestApp } from '../support/app';

const payload = JSON.stringify({
  vehicleId: 'v1',
  cityId: 'c1',
  mode: 'structured',
  category: 'mall',
  placeId: 'm1',
  environment: 'indoor',
  latitude: -6.914744,
  longitude: 107.60981,
  locationSource: 'manual',
  tariff: { type: 'free' },
});
const jpeg = Buffer.from('ffd8ffe000104a464946', 'hex');
const png = Buffer.from('89504e470d0a1a0a', 'hex');
const webp = Buffer.from('524946460000000057454250', 'hex');
const photo = {
  kind: 'vehicle',
  storageKey: 'vehicle-key',
  mimeType: 'image/jpeg',
};
const landmark = {
  kind: 'landmark',
  storageKey: 'landmark-key',
  mimeType: 'image/png',
};
const row: ParkingSessionRow = {
  id: 's1',
  vehicleId: 'v1',
  vehicle: {
    id: 'v1',
    name: 'Brio',
    type: 'car',
    plate: 'D 1234 ABC',
    color: 'Putih',
    isPrimary: true,
    archivedAt: null,
  },
  cityId: 'c1',
  city: { name: 'Bandung' },
  placeId: 'm1',
  place: { name: 'Mall Contoh' },
  placeName: null,
  mode: 'structured',
  category: 'mall',
  environment: 'indoor',
  floor: null,
  zone: null,
  pillar: null,
  notes: null,
  latitude: -6.914744,
  longitude: 107.60981,
  locationSource: 'manual',
  tariffType: 'free',
  flatFee: null,
  firstHour: null,
  nextHour: null,
  maxPerSession: null,
  status: 'active',
  startedAt: new Date('2027-01-02T13:00:00.000Z'),
  completedAt: null,
  reminderAt: null,
  finalEstimatedCost: null,
  photos: [
    { id: 'p1', kind: 'vehicle' },
    { id: 'p2', kind: 'landmark' },
  ],
};

const tx = {
  $queryRaw: jest.fn(),
  city: { count: jest.fn() },
  parkingPlace: { count: jest.fn() },
  parkingSession: { count: jest.fn(), create: jest.fn() },
};
const prisma = {
  $transaction: jest.fn(
    async (operation: (transaction: typeof tx) => Promise<unknown>) =>
      operation(tx),
  ),
};
const photos = { save: jest.fn(), remove: jest.fn() };
let owner: Awaited<ReturnType<typeof buildTestApp>>;
let other: Awaited<ReturnType<typeof buildTestApp>>;
let anonymous: Awaited<ReturnType<typeof buildTestApp>>;

beforeAll(async () => {
  const override = (builder: TestingModuleBuilder) =>
    builder
      .overrideProvider(PrismaService)
      .useValue(prisma)
      .overrideProvider(PhotoStorage)
      .useValue(photos);
  owner = await buildTestApp({ userId: 'u1', override });
  other = await buildTestApp({ userId: 'u2', override });
  anonymous = await buildTestApp({ override });
});

beforeEach(() => {
  jest.clearAllMocks();
  tx.$queryRaw.mockImplementation(
    async (_query: unknown, vehicleId: string, userId: string) =>
      vehicleId === 'v1' && userId === 'u1' ? [{ archivedAt: null }] : [],
  );
  tx.city.count.mockResolvedValue(1);
  tx.parkingPlace.count.mockResolvedValue(1);
  tx.parkingSession.count.mockResolvedValue(0);
  tx.parkingSession.create.mockResolvedValue(row);
  photos.save.mockImplementation(async (_file: unknown, kind: string) =>
    kind === 'vehicle' ? photo : landmark,
  );
  photos.remove.mockResolvedValue(undefined);
});

afterAll(async () => {
  await owner.app.close();
  await other.app.close();
  await anonymous.app.close();
});

test('creates a session with multipart payload and both photos', async () => {
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .attach('landmarkPhoto', png, {
      filename: 'landmark.png',
      contentType: 'image/png',
    })
    .expect(201, { data: toParkingSessionResponse(row) });
  expect(photos.save).toHaveBeenNthCalledWith(
    1,
    expect.objectContaining({ buffer: jpeg, mimetype: 'image/jpeg' }),
    'vehicle',
  );
  expect(photos.save).toHaveBeenNthCalledWith(
    2,
    expect.objectContaining({ buffer: png, mimetype: 'image/png' }),
    'landmark',
  );
  expect(tx.parkingSession.create).toHaveBeenCalledWith(
    expect.objectContaining({
      data: expect.objectContaining({
        userId: 'u1',
        vehicleId: 'v1',
        cityId: 'c1',
        photos: { create: [photo, landmark] },
      }),
    }),
  );
  expect(photos.remove).not.toHaveBeenCalled();
});

test('accepts a WebP vehicle photo without a landmark', async () => {
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', webp, {
      filename: 'vehicle.webp',
      contentType: 'image/webp',
    })
    .expect(201);
  expect(photos.save).toHaveBeenCalledTimes(1);
});

test('rejects another account vehicle and cleans the uploaded photo', async () => {
  await request(other.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(404);
  expect(tx.parkingSession.create).not.toHaveBeenCalled();
  expect(photos.remove).toHaveBeenCalledWith('vehicle-key');
});

test('rejects anonymous requests before saving photos', async () => {
  await request(anonymous.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(401);
  expect(photos.save).not.toHaveBeenCalled();
});

test('rejects malformed payload and missing or invalid photos', async () => {
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', '{')
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(422);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .expect(422);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', Buffer.from('not an image'), {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(422);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.txt',
      contentType: 'text/plain',
    })
    .expect(422);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .attach('landmarkPhoto', Buffer.alloc(0), {
      filename: 'landmark.png',
      contentType: 'image/png',
    })
    .expect(422);
  expect(photos.save).not.toHaveBeenCalled();
});

test('rejects duplicate photo fields', async () => {
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', jpeg, {
      filename: 'one.jpg',
      contentType: 'image/jpeg',
    })
    .attach('vehiclePhoto', jpeg, {
      filename: 'two.jpg',
      contentType: 'image/jpeg',
    })
    .expect(422);
  expect(photos.save).not.toHaveBeenCalled();
});

test('accepts 10 MiB per photo and rejects a larger photo', async () => {
  const limit = 10 * 1024 * 1024;
  const accepted = Buffer.alloc(limit);
  jpeg.copy(accepted);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', accepted, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(201);

  const oversized = Buffer.alloc(limit + 1);
  jpeg.copy(oversized);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', payload)
    .attach('vehiclePhoto', oversized, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(413);
  expect(photos.save).toHaveBeenCalledTimes(1);
});

test('accepts a 128 KiB payload and rejects a larger field', async () => {
  const prefix = `${payload.slice(0, -1)},"notes":"`;
  const suffix = '"}';
  const exact =
    prefix +
    'x'.repeat(128 * 1024 - Buffer.byteLength(prefix + suffix)) +
    suffix;
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', exact)
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(201);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', 'x'.repeat(128 * 1024 + 1))
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(413);
  await request(owner.app.getHttpServer())
    .post('/api/sessions')
    .field('payload', 'x'.repeat(128 * 1024 + 2))
    .attach('vehiclePhoto', jpeg, {
      filename: 'vehicle.jpg',
      contentType: 'image/jpeg',
    })
    .expect(413);
  expect(photos.save).toHaveBeenCalledTimes(1);
});

test('reports that photo storage is not implemented without an override', async () => {
  const fixture = await buildTestApp({ userId: 'u1' });
  try {
    await request(fixture.app.getHttpServer())
      .post('/api/sessions')
      .field('payload', payload)
      .attach('vehiclePhoto', jpeg, {
        filename: 'vehicle.jpg',
        contentType: 'image/jpeg',
      })
      .expect(501, {
        error: {
          code: 'NOT_IMPLEMENTED',
          message: 'Modul belum diimplementasikan.',
        },
      });
  } finally {
    await fixture.app.close();
  }
});

test('does not remove photos when the transaction result is uncertain', async () => {
  const logger = jest
    .spyOn(Logger.prototype, 'error')
    .mockImplementation(() => {});
  try {
    prisma.$transaction.mockRejectedValueOnce(new Error('Connection lost'));
    await request(owner.app.getHttpServer())
      .post('/api/sessions')
      .field('payload', payload)
      .attach('vehiclePhoto', jpeg, {
        filename: 'vehicle.jpg',
        contentType: 'image/jpeg',
      })
      .expect(503, {
        error: {
          code: 'SAVE_UNCERTAIN',
          message:
            'Hasil penyimpanan belum diketahui. Periksa sesi aktif sebelum mencoba lagi.',
        },
      });
    expect(photos.remove).not.toHaveBeenCalled();
  } finally {
    logger.mockRestore();
  }
});
