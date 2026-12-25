import {
  toParkingSessionResponse,
  type ParkingSessionRow,
} from '../src/common/parking-session-response';
import { operations } from './support/app';

const active: ParkingSessionRow = {
  id: 's1',
  vehicleId: 'v1',
  cityId: 'c1',
  city: { name: 'Bandung' },
  vehicle: {
    id: 'v1',
    name: 'Brio',
    type: 'car',
    plate: 'D 1234 ABC',
    color: 'Putih',
    isPrimary: true,
    archivedAt: null,
  },
  mode: 'structured',
  category: 'mall',
  placeId: 'm1',
  place: { name: 'Mall Contoh' },
  placeName: 'Ignored manual name',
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
  startedAt: new Date('2026-12-21T10:00:00+07:00'),
  completedAt: null,
  reminderAt: new Date('2026-12-21T03:45:00Z'),
  finalEstimatedCost: null,
  photos: [
    { id: 'p1', kind: 'vehicle' },
    { id: 'p2', kind: 'landmark' },
  ],
};

function expectExample(row: ParkingSessionRow, operation: string) {
  const { data } = operations[operation].response as {
    data: ReturnType<typeof toParkingSessionResponse>;
  };
  const utc = (value: string | null) =>
    value === null ? null : new Date(value).toISOString();
  expect(toParkingSessionResponse(row)).toEqual({
    ...data,
    startedAt: utc(data.startedAt),
    completedAt: utc(data.completedAt),
    reminderAt: utc(data.reminderAt),
  });
}

test('structured indoor active session matches create and detail examples, without leaking metadata', () => {
  const row = {
    ...active,
    userId: 'private',
    vehicle: { ...active.vehicle, userId: 'private' },
    photos: active.photos.map((photo) => ({
      ...photo,
      storageKey: '/private/file',
      mimeType: 'image/jpeg',
    })),
  };
  expectExample(row, 'POST /sessions');
  expectExample(row, 'GET /sessions/:id');
  expectExample(
    { ...row, reminderAt: new Date('2026-12-21T03:50:00Z') },
    'PATCH /sessions/:id/reminder',
  );
});

test('completed session matches completion and history examples', () => {
  const row = {
    ...active,
    status: 'completed',
    completedAt: new Date('2026-12-21T05:35:00Z'),
    reminderAt: null,
    finalEstimatedCost: 13000,
  };
  expectExample(row, 'PATCH /sessions/:id/complete');
  const { data } = operations['GET /sessions'].response as { data: object[] };
  expect(data).toEqual([
    JSON.parse(
      JSON.stringify(toParkingSessionResponse(row)).replaceAll('.000Z', 'Z'),
    ),
  ]);
});

test('outdoor free-form session preserves manual names and nullable fields', () => {
  const row = {
    ...active,
    mode: 'free',
    category: null,
    placeId: null,
    place: null,
    placeName: 'Kampus',
    environment: 'outdoor',
    floor: null,
    zone: null,
    pillar: null,
    notes: null,
    locationSource: 'gps',
    tariffType: 'free',
    firstHour: null,
    nextHour: null,
    maxPerSession: null,
    photos: active.photos.slice(0, 1),
  };
  expect(toParkingSessionResponse(row)).toMatchObject({
    placeName: 'Kampus',
    placeId: null,
    category: null,
    floor: null,
    zone: null,
    pillar: null,
    notes: null,
    finalEstimatedCost: null,
    tariff: { type: 'free' },
    photos: [{ id: 'p1', kind: 'vehicle' }],
  });
  expect(
    toParkingSessionResponse({ ...row, placeName: null }).placeName,
  ).toBeNull();
});

test('flat fee and uncapped hourly tariffs expose only applicable fields', () => {
  expect(
    toParkingSessionResponse({
      ...active,
      tariffType: 'flat',
      flatFee: 7000,
      firstHour: null,
      nextHour: null,
      maxPerSession: null,
    }).tariff,
  ).toEqual({ type: 'flat', flatFee: 7000 });
  expect(
    toParkingSessionResponse({ ...active, maxPerSession: null }).tariff,
  ).toEqual({ type: 'hourly', firstHour: 5000, nextHour: 4000 });
});
