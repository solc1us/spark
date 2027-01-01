import request from 'supertest';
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
