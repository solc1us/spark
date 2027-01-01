import request from 'supertest';
import {
  toParkingSessionResponse,
  type ParkingSessionRow,
} from '../../src/common/parking-session-response';
import { PrismaService } from '../../src/prisma/prisma.service';
import { buildTestApp, expectPending } from '../support/app';

function makeRow(
  overrides: Partial<ParkingSessionRow> = {},
): ParkingSessionRow {
  return {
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
    floor: 'B2',
    zone: 'C',
    pillar: '12',
    notes: 'Dekat lift utama',
    latitude: -6.914744,
    longitude: 107.60981,
    locationSource: 'manual',
    tariffType: 'hourly',
    flatFee: null,
    firstHour: 5000,
    nextHour: 4000,
    maxPerSession: 30000,
    status: 'active',
    startedAt: new Date('2026-12-21T03:00:00Z'),
    completedAt: null,
    reminderAt: new Date('2026-12-21T03:45:00Z'),
    finalEstimatedCost: null,
    photos: [
      { id: 'p1', kind: 'vehicle' },
      { id: 'p2', kind: 'landmark' },
    ],
    ...overrides,
  };
}

interface FindManyArgs {
  where: { userId: string; status: string };
  orderBy: Array<Record<string, 'asc' | 'desc'>>;
}

describe('Overview endpoints', () => {
  const findMany = jest.fn<Promise<ParkingSessionRow[]>, [FindManyArgs]>();
  let fixture: Awaited<ReturnType<typeof buildTestApp>>;

  beforeAll(async () => {
    fixture = await buildTestApp({
      userId: 'u1',
      override: (builder) => {
        builder.overrideProvider(PrismaService).useValue({
          $queryRaw: jest.fn().mockResolvedValue([{ ok: 1 }]),
          parkingSession: { findMany },
        });
      },
    });
  });

  beforeEach(() => {
    findMany.mockReset();
  });

  afterAll(async () => {
    await fixture?.app.close();
  });

  test('GET /sessions defaults to active sessions for current user', async () => {
    const row = makeRow();
    findMany.mockResolvedValue([row]);

    const res = await request(fixture.app.getHttpServer())
      .get('/api/sessions')
      .expect(200);

    expect(findMany).toHaveBeenCalledTimes(1);
    expect(findMany.mock.calls[0]?.[0].where).toEqual({
      userId: 'u1',
      status: 'active',
    });
    expect(findMany.mock.calls[0]?.[0].orderBy).toEqual([
      { startedAt: 'desc' },
    ]);
    expect(res.body).toEqual({ data: [toParkingSessionResponse(row)] });
  });

  test('GET /sessions?status=completed returns completed sessions', async () => {
    const row = makeRow({
      id: 's2',
      vehicleId: 'v2',
      vehicle: {
        id: 'v2',
        name: 'Vario',
        type: 'motorcycle',
        plate: 'D 5678 XYZ',
        color: 'Hitam',
        isPrimary: false,
        archivedAt: null,
      },
      cityId: 'c2',
      city: { name: 'Jakarta' },
      placeId: null,
      place: null,
      placeName: 'Taman Contoh',
      mode: 'free',
      category: null,
      environment: 'outdoor',
      floor: null,
      zone: null,
      pillar: null,
      notes: null,
      latitude: -6.1754,
      longitude: 106.8272,
      locationSource: 'gps',
      tariffType: 'flat',
      flatFee: 5000,
      firstHour: null,
      nextHour: null,
      maxPerSession: null,
      status: 'completed',
      startedAt: new Date('2026-12-20T03:00:00Z'),
      completedAt: new Date('2026-12-20T04:30:00Z'),
      reminderAt: null,
      finalEstimatedCost: 5000,
      photos: [{ id: 'p3', kind: 'vehicle' }],
    });
    findMany.mockResolvedValue([row]);

    const res = await request(fixture.app.getHttpServer())
      .get('/api/sessions?status=completed')
      .expect(200);

    expect(findMany).toHaveBeenCalledTimes(1);
    expect(findMany.mock.calls[0]?.[0].where).toEqual({
      userId: 'u1',
      status: 'completed',
    });
    expect(findMany.mock.calls[0]?.[0].orderBy).toEqual([
      { completedAt: 'desc' },
      { startedAt: 'desc' },
    ]);
    expect(res.body).toEqual({ data: [toParkingSessionResponse(row)] });
  });

  test('GET /sessions rejects invalid status with 422', async () => {
    await request(fixture.app.getHttpServer())
      .get('/api/sessions?status=invalid')
      .expect(422, {
        error: {
          code: 'INVALID_INPUT',
          message: 'Periksa kembali data yang dikirim.',
        },
      });
    expect(findMany).not.toHaveBeenCalled();
  });

  test('GET /sessions isolates sessions for u2', async () => {
    const otherFindMany = jest
      .fn<Promise<ParkingSessionRow[]>, [FindManyArgs]>()
      .mockResolvedValue([]);
    const other = await buildTestApp({
      userId: 'u2',
      override: (builder) => {
        builder.overrideProvider(PrismaService).useValue({
          $queryRaw: jest.fn().mockResolvedValue([{ ok: 1 }]),
          parkingSession: { findMany: otherFindMany },
        });
      },
    });

    try {
      await request(other.app.getHttpServer())
        .get('/api/sessions')
        .expect(200, { data: [] });
      expect(otherFindMany).toHaveBeenCalledTimes(1);
      expect(otherFindMany.mock.calls[0]?.[0].where).toEqual({
        userId: 'u2',
        status: 'active',
      });
    } finally {
      await other.app.close();
    }
  });

  test('GET /sessions rejects unauthenticated request with 401', async () => {
    const unauth = await buildTestApp();
    try {
      await request(unauth.app.getHttpServer())
        .get('/api/sessions')
        .expect(401, {
          error: {
            code: 'UNAUTHORIZED',
            message: 'Silakan masuk kembali.',
          },
        });
    } finally {
      await unauth.app.close();
    }
  });

  test('Phase 1 placeholder: GET /statistics', async () => {
    await expectPending(fixture.app, 'GET /statistics');
  });
});
