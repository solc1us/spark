import { Test } from '@nestjs/testing';
import type { ParkingSessionRow } from '../../src/common/parking-session-response';
import { parkingSessionSelect } from '../../src/common/parking-session-response';
import { parseCreateSessionPayload } from '../../src/modules/parking-create/parking-create-payload';
import { ParkingCreateRepository } from '../../src/modules/parking-create/parking-create.repository';
import { PrismaService } from '../../src/prisma/prisma.service';

const startedAt = new Date('2027-01-02T13:00:00.000Z');
const vehiclePhoto = {
  kind: 'vehicle' as const,
  storageKey: 'vehicle-key',
  mimeType: 'image/jpeg',
};
const landmarkPhoto = {
  kind: 'landmark' as const,
  storageKey: 'landmark-key',
  mimeType: 'image/jpeg',
};
const payload = parseCreateSessionPayload(
  JSON.stringify({
    vehicleId: 'v1',
    cityId: 'c1',
    mode: 'structured',
    category: 'mall',
    placeId: 'm1',
    environment: 'indoor',
    floor: 'B2',
    zone: 'C',
    pillar: '12',
    notes: 'Dekat lift',
    latitude: -6.914744,
    longitude: 107.60981,
    locationSource: 'manual',
    tariff: {
      type: 'hourly',
      firstHour: 5000,
      nextHour: 4000,
      maxPerSession: 30000,
    },
    reminderMinutes: 45,
  }),
);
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
  floor: 'B2',
  zone: 'C',
  pillar: '12',
  notes: 'Dekat lift',
  latitude: -6.914744,
  longitude: 107.60981,
  locationSource: 'manual',
  tariffType: 'hourly',
  flatFee: null,
  firstHour: 5000,
  nextHour: 4000,
  maxPerSession: 30000,
  status: 'active',
  startedAt,
  completedAt: null,
  reminderAt: new Date('2027-01-02T13:45:00.000Z'),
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
let repository: ParkingCreateRepository;

beforeAll(async () => {
  const module = await Test.createTestingModule({
    providers: [
      ParkingCreateRepository,
      { provide: PrismaService, useValue: prisma },
    ],
  }).compile();
  repository = module.get(ParkingCreateRepository);
});

beforeEach(() => {
  jest.clearAllMocks();
  tx.$queryRaw.mockResolvedValue([{ archivedAt: null }]);
  tx.city.count.mockResolvedValue(1);
  tx.parkingPlace.count.mockResolvedValue(1);
  tx.parkingSession.count.mockResolvedValue(0);
  tx.parkingSession.create.mockResolvedValue(row);
  jest.useFakeTimers().setSystemTime(startedAt);
});

afterEach(() => jest.useRealTimers());

test('creates a session and its photos after reference checks in one transaction', async () => {
  const result = await repository.create(
    'u1',
    payload,
    vehiclePhoto,
    landmarkPhoto,
  );
  expect(prisma.$transaction).toHaveBeenCalledTimes(1);
  expect(tx.$queryRaw).toHaveBeenCalledWith(
    expect.arrayContaining([expect.stringContaining('FOR UPDATE')]),
    'v1',
    'u1',
  );
  expect(tx.parkingSession.create).toHaveBeenCalledWith({
    data: {
      userId: 'u1',
      vehicleId: 'v1',
      cityId: 'c1',
      mode: 'structured',
      category: 'mall',
      placeId: 'm1',
      placeName: null,
      environment: 'indoor',
      floor: 'B2',
      zone: 'C',
      pillar: '12',
      notes: 'Dekat lift',
      latitude: -6.914744,
      longitude: 107.60981,
      locationSource: 'manual',
      tariffType: 'hourly',
      firstHour: 5000,
      nextHour: 4000,
      maxPerSession: 30000,
      startedAt,
      reminderAt: new Date('2027-01-02T13:45:00.000Z'),
      photos: { create: [vehiclePhoto, landmarkPhoto] },
    },
    select: parkingSessionSelect,
  });
  expect(result).toMatchObject({
    id: 's1',
    placeName: 'Mall Contoh',
    startedAt: startedAt.toISOString(),
    reminderAt: '2027-01-02T13:45:00.000Z',
    photos: [
      { id: 'p1', kind: 'vehicle' },
      { id: 'p2', kind: 'landmark' },
    ],
  });
  expect(result.photos[0]).not.toHaveProperty('storageKey');
  expect(tx.$queryRaw.mock.invocationCallOrder[0]).toBeLessThan(
    tx.parkingSession.create.mock.invocationCallOrder[0],
  );
});

test.each([
  [{ type: 'free' as const }, { tariffType: 'free' }],
  [
    { type: 'flat' as const, flatFee: 7000 },
    { tariffType: 'flat', flatFee: 7000 },
  ],
])(
  'stores %s tariff with one photo and no reminder',
  async (tariff, columns) => {
    const resultRow = {
      ...row,
      tariffType: tariff.type,
      flatFee: tariff.type === 'flat' ? tariff.flatFee : null,
      firstHour: null,
      nextHour: null,
      maxPerSession: null,
      reminderAt: null,
      photos: [row.photos[0]],
    };
    tx.parkingSession.create.mockResolvedValueOnce(resultRow);
    const result = await repository.create(
      'u1',
      { ...payload, tariff, reminderMinutes: null },
      vehiclePhoto,
    );
    expect(tx.parkingSession.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          ...columns,
          reminderAt: null,
          photos: { create: [vehiclePhoto] },
        }),
      }),
    );
    expect(result.tariff).toEqual(tariff);
    expect(result.reminderAt).toBeNull();
  },
);

test('stores an hourly tariff without a cap', async () => {
  tx.parkingSession.create.mockResolvedValueOnce({
    ...row,
    maxPerSession: null,
  });
  const tariff = { type: 'hourly' as const, firstHour: 5000, nextHour: 4000 };
  const result = await repository.create(
    'u1',
    { ...payload, tariff },
    vehiclePhoto,
  );
  expect(tx.parkingSession.create).toHaveBeenCalledWith(
    expect.objectContaining({
      data: expect.objectContaining({ maxPerSession: null }),
    }),
  );
  expect(result.tariff).toEqual(tariff);
});

test('does not insert if the vehicle is unavailable', async () => {
  tx.$queryRaw.mockResolvedValueOnce([]);
  await expect(
    repository.create('u1', payload, vehiclePhoto),
  ).rejects.toMatchObject({
    original: expect.objectContaining({ code: 'NOT_FOUND', status: 404 }),
  });
  expect(tx.parkingSession.create).not.toHaveBeenCalled();
});

test('propagates database failures without returning a session', async () => {
  tx.parkingSession.create.mockRejectedValueOnce(
    new Error('database unavailable'),
  );
  await expect(
    repository.create('u1', payload, vehiclePhoto),
  ).rejects.toMatchObject({
    original: expect.objectContaining({ message: 'database unavailable' }),
  });
});

test('rejects mismatched photo kinds before starting a transaction', async () => {
  await expect(repository.create('u1', payload, landmarkPhoto)).rejects.toThrow(
    'Jenis foto parkir tidak sesuai.',
  );
  await expect(
    repository.create('u1', payload, vehiclePhoto, vehiclePhoto),
  ).rejects.toThrow('Jenis foto parkir tidak sesuai.');
  expect(prisma.$transaction).not.toHaveBeenCalled();
});
