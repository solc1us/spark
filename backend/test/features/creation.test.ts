import { ConfigService } from '@nestjs/config';
import request from 'supertest';
import { parseCreateSessionPayload } from '../../src/modules/parking-create/parking-create-payload';
import { validateCreateReferences } from '../../src/modules/parking-create/parking-create-references';
import { PrismaService } from '../../src/prisma/prisma.service';
import { buildTestApp, expectPending, operations } from '../support/app';

const city = {
  id: 'c1',
  name: 'Bandung',
  latitude: -6.917,
  longitude: 107.61,
};
const mall = {
  id: 'm1',
  name: 'Mall Contoh',
  cityId: 'c1',
  category: 'mall',
  latitude: -6.9147,
  longitude: 107.6098,
};

const prisma = {
  city: { findMany: jest.fn() },
  parkingPlace: { findMany: jest.fn() },
};

let fixture: Awaited<ReturnType<typeof buildTestApp>>;
beforeAll(async () => {
  fixture = await buildTestApp({
    userId: 'u1',
    override: (builder) =>
      builder.overrideProvider(PrismaService).useValue(prisma),
  });
});
beforeEach(() => {
  jest.resetAllMocks();
  prisma.city.findMany.mockResolvedValue([city]);
  prisma.parkingPlace.findMany.mockResolvedValue([mall]);
});
afterAll(async () => {
  await fixture?.app.close();
});

test('GET /cities returns the city catalog in the agreed response format', async () => {
  await request(fixture.app.getHttpServer())
    .get('/api/cities')
    .expect(200, operations['GET /cities'].response);
  expect(prisma.city.findMany).toHaveBeenCalledWith({
    select: { id: true, name: true, latitude: true, longitude: true },
    orderBy: { name: 'asc' },
  });
});

test('GET /places selects malls for the requested city', async () => {
  await request(fixture.app.getHttpServer())
    .get('/api/places')
    .query({ cityId: 'c1' })
    .expect(200, operations['GET /places'].response);
  expect(prisma.parkingPlace.findMany).toHaveBeenCalledWith({
    where: { cityId: 'c1', category: 'mall' },
    select: {
      id: true,
      name: true,
      cityId: true,
      category: true,
      latitude: true,
      longitude: true,
    },
    orderBy: { name: 'asc' },
  });
});

test('GET /places returns an empty list when there are no malls', async () => {
  prisma.parkingPlace.findMany.mockResolvedValue([]);
  await request(fixture.app.getHttpServer())
    .get('/api/places')
    .query({ cityId: 'c2' })
    .expect(200, { data: [] });
  expect(prisma.parkingPlace.findMany).toHaveBeenCalledWith(
    expect.objectContaining({ where: { cityId: 'c2', category: 'mall' } }),
  );
});

test.each([
  '/api/places',
  '/api/places?cityId=',
  '/api/places?cityId=%20%20',
  '/api/places?cityId=c1&cityId=c2',
])('GET %s rejects a missing or invalid city', async (path) => {
  await request(fixture.app.getHttpServer())
    .get(path)
    .expect(422, {
      error: { code: 'INVALID_INPUT', message: 'Pilih kota terlebih dahulu.' },
    });
  expect(prisma.parkingPlace.findMany).not.toHaveBeenCalled();
});

test('database failures are not returned as an empty catalog', async () => {
  prisma.city.findMany.mockRejectedValue(new Error('database unavailable'));
  await request(fixture.app.getHttpServer())
    .get('/api/cities')
    .expect(500, {
      error: {
        code: 'INTERNAL_ERROR',
        message: 'Proses gagal. Silakan coba lagi.',
      },
    });
});

test('catalog endpoints remain protected by the real authentication guard', async () => {
  const { app } = await buildTestApp();
  try {
    await request(app.getHttpServer()).get('/api/cities').expect(401);
    await request(app.getHttpServer()).get('/api/places?cityId=c1').expect(401);
  } finally {
    await app.close();
  }
});

test('POST /sessions remains a Phase 1 placeholder', async () => {
  await expectPending(fixture.app, 'POST /sessions');
});

describe('session creation validation', () => {
  const mallPayload = {
    vehicleId: 'v1',
    cityId: 'c1',
    mode: 'structured',
    category: 'mall',
    placeId: 'm1',
    environment: 'indoor',
    latitude: -6.914744,
    longitude: 107.60981,
    locationSource: 'manual',
    tariff: { type: 'hourly', firstHour: 5000, nextHour: 4000 },
    reminderMinutes: 45,
  };

  test('accepts a mall, manual place, and free mode', () => {
    expect(
      parseCreateSessionPayload(JSON.stringify(mallPayload)),
    ).toMatchObject({ ...mallPayload, placeName: null, notes: null });
    expect(
      parseCreateSessionPayload(
        JSON.stringify({
          ...mallPayload,
          category: 'event',
          placeId: null,
          placeName: 'Lapangan',
          tariff: { type: 'flat', flatFee: 2147483647 },
        }),
      ),
    ).toMatchObject({ category: 'event', placeName: 'Lapangan' });
    expect(
      parseCreateSessionPayload(
        JSON.stringify({
          ...mallPayload,
          mode: 'free',
          category: null,
          placeId: null,
          placeName: 'Tepi jalan',
          tariff: { type: 'free' },
          reminderMinutes: null,
        }),
      ),
    ).toMatchObject({ mode: 'free', placeName: 'Tepi jalan' });
  });

  describe('session reference validation', () => {
    const payload = parseCreateSessionPayload(
      JSON.stringify({
        vehicleId: 'v1',
        cityId: 'c1',
        mode: 'structured',
        category: 'mall',
        placeId: 'm1',
        environment: 'indoor',
        latitude: -6.9,
        longitude: 107.6,
        locationSource: 'manual',
        tariff: { type: 'free' },
      }),
    );
    let tx: PrismaService;

    beforeEach(() => {
      tx = new PrismaService(
        new ConfigService({
          DATABASE_URL: 'postgresql://unused@127.0.0.1/spark_unit',
        }),
      );
      jest.spyOn(tx, '$queryRaw').mockResolvedValue([{ archivedAt: null }]);
      jest.spyOn(tx.parkingSession, 'count').mockResolvedValue(0);
      jest.spyOn(tx.city, 'count').mockResolvedValue(1);
      jest.spyOn(tx.parkingPlace, 'count').mockResolvedValue(1);
    });

    afterEach(async () => {
      jest.restoreAllMocks();
      await tx.$disconnect();
    });

    test('locks the owned vehicle and checks active session, city, and mall', async () => {
      await expect(
        validateCreateReferences(tx, 'u1', payload),
      ).resolves.toBeUndefined();
      expect(tx.$queryRaw).toHaveBeenCalledWith(
        expect.arrayContaining([expect.stringContaining('FOR UPDATE')]),
        'v1',
        'u1',
      );
      expect(tx.parkingSession.count).toHaveBeenCalledWith({
        where: { userId: 'u1', vehicleId: 'v1', status: 'active' },
      });
      expect(tx.city.count).toHaveBeenCalledWith({ where: { id: 'c1' } });
      expect(tx.parkingPlace.count).toHaveBeenCalledWith({
        where: { id: 'm1', cityId: 'c1', category: 'mall' },
      });
    });

    test("rejects a missing or another user's vehicle without checking other data", async () => {
      jest.mocked(tx.$queryRaw).mockResolvedValueOnce([]);
      await expect(
        validateCreateReferences(tx, 'u2', payload),
      ).rejects.toMatchObject({
        code: 'NOT_FOUND',
        status: 404,
      });
      expect(tx.parkingSession.count).not.toHaveBeenCalled();
      expect(tx.city.count).not.toHaveBeenCalled();
    });

    test('rejects archived vehicles and vehicles with an active session', async () => {
      jest
        .mocked(tx.$queryRaw)
        .mockResolvedValueOnce([{ archivedAt: new Date() }]);
      await expect(
        validateCreateReferences(tx, 'u1', payload),
      ).rejects.toMatchObject({
        code: 'CONFLICT',
        status: 409,
      });
      expect(tx.parkingSession.count).not.toHaveBeenCalled();

      jest.mocked(tx.parkingSession.count).mockResolvedValueOnce(1);
      await expect(
        validateCreateReferences(tx, 'u1', payload),
      ).rejects.toMatchObject({
        code: 'CONFLICT',
        status: 409,
      });
      expect(tx.city.count).not.toHaveBeenCalled();
    });

    test('rejects an unavailable city or mall from a different city', async () => {
      jest.mocked(tx.city.count).mockResolvedValueOnce(0);
      await expect(
        validateCreateReferences(tx, 'u1', payload),
      ).rejects.toMatchObject({
        code: 'INVALID_INPUT',
        status: 422,
      });
      expect(tx.parkingPlace.count).not.toHaveBeenCalled();

      jest.mocked(tx.parkingPlace.count).mockResolvedValueOnce(0);
      await expect(
        validateCreateReferences(tx, 'u1', payload),
      ).rejects.toMatchObject({
        code: 'INVALID_INPUT',
        status: 422,
      });
    });

    test('does not request a mall for a manual place', async () => {
      await validateCreateReferences(tx, 'u1', {
        ...payload,
        category: 'event',
        placeId: null,
        placeName: 'Lapangan',
      });
      expect(tx.parkingPlace.count).not.toHaveBeenCalled();
    });
  });

  test('accepts coordinate limits and a zero hourly cap', () => {
    expect(
      parseCreateSessionPayload(
        JSON.stringify({
          ...mallPayload,
          latitude: 90,
          longitude: -180,
          tariff: {
            type: 'hourly',
            firstHour: 0,
            nextHour: 0,
            maxPerSession: 0,
          },
        }),
      ),
    ).toMatchObject({
      latitude: 90,
      longitude: -180,
      tariff: { maxPerSession: 0 },
    });
  });

  test.each([
    ['missing vehicle', { vehicleId: '  ' }],
    ['missing city', { cityId: null }],
    ['mall without place', { placeId: null }],
    ['manual place without name', { category: 'other', placeId: null }],
    ['free with a category', { mode: 'free', placeId: null }],
    ['invalid environment', { environment: 'unknown' }],
    ['latitude out of range', { latitude: 90.01 }],
    ['longitude out of range', { longitude: -180.01 }],
    ['invalid location source', { locationSource: 'unknown' }],
    ['invalid optional field', { notes: 123 }],
    ['zero reminder', { reminderMinutes: 0 }],
    ['fractional reminder', { reminderMinutes: 1.5 }],
    [
      'reminder beyond supported dates',
      { reminderMinutes: Number.MAX_SAFE_INTEGER },
    ],
    ['negative tariff', { tariff: { type: 'flat', flatFee: -1 } }],
    ['oversized tariff', { tariff: { type: 'flat', flatFee: 2147483648 } }],
    ['fractional tariff', { tariff: { type: 'flat', flatFee: 1.5 } }],
    ['missing hourly fee', { tariff: { type: 'hourly', firstHour: 100 } }],
    [
      'negative hourly cap',
      {
        tariff: {
          type: 'hourly',
          firstHour: 1,
          nextHour: 1,
          maxPerSession: -1,
        },
      },
    ],
    ['unexpected free tariff fee', { tariff: { type: 'free', flatFee: 1 } }],
  ])('rejects %s', (_description, changes) => {
    expect(() =>
      parseCreateSessionPayload(JSON.stringify({ ...mallPayload, ...changes })),
    ).toThrow(expect.objectContaining({ code: 'INVALID_INPUT', status: 422 }));
  });

  test.each([undefined, null, {}, '', '{', 'null', '[]'])(
    'rejects malformed or non-object payload %p',
    (raw) => {
      expect(() => parseCreateSessionPayload(raw)).toThrow(
        expect.objectContaining({ code: 'INVALID_INPUT', status: 422 }),
      );
    },
  );
});
