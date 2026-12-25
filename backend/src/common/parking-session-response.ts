import type { Prisma } from '@prisma/client';
import type { Tariff } from './tariff';

export const parkingSessionSelect = {
  id: true,
  vehicleId: true,
  vehicle: {
    select: {
      id: true,
      name: true,
      type: true,
      plate: true,
      color: true,
      isPrimary: true,
      archivedAt: true,
    },
  },
  cityId: true,
  city: { select: { name: true } },
  placeId: true,
  place: { select: { name: true } },
  placeName: true,
  mode: true,
  category: true,
  environment: true,
  floor: true,
  zone: true,
  pillar: true,
  notes: true,
  latitude: true,
  longitude: true,
  locationSource: true,
  tariffType: true,
  flatFee: true,
  firstHour: true,
  nextHour: true,
  maxPerSession: true,
  status: true,
  startedAt: true,
  completedAt: true,
  reminderAt: true,
  finalEstimatedCost: true,
  photos: { select: { id: true, kind: true }, orderBy: { kind: 'desc' } },
} as const satisfies Prisma.ParkingSessionSelect;

export type ParkingSessionRow = Prisma.ParkingSessionGetPayload<{
  select: typeof parkingSessionSelect;
}>;
export type ParkingSessionResponse = ReturnType<
  typeof toParkingSessionResponse
>;

function mapTariff(row: ParkingSessionRow): Tariff {
  if (row.tariffType === 'free') return { type: 'free' };
  if (row.tariffType === 'flat' && row.flatFee !== null) {
    return { type: 'flat', flatFee: row.flatFee };
  }
  if (
    row.tariffType === 'hourly' &&
    row.firstHour !== null &&
    row.nextHour !== null
  ) {
    return {
      type: 'hourly',
      firstHour: row.firstHour,
      nextHour: row.nextHour,
      ...(row.maxPerSession === null
        ? {}
        : { maxPerSession: row.maxPerSession }),
    };
  }
  throw new Error('Invalid stored tariff');
}

/** Maps an already authorized row. Keep ownership checks in the querying feature. */
export function toParkingSessionResponse(row: ParkingSessionRow) {
  return {
    id: row.id,
    vehicleId: row.vehicleId,
    vehicle: {
      id: row.vehicle.id,
      name: row.vehicle.name,
      type: row.vehicle.type,
      plate: row.vehicle.plate,
      color: row.vehicle.color,
      isPrimary: row.vehicle.isPrimary,
      archivedAt: row.vehicle.archivedAt?.toISOString() ?? null,
    },
    cityId: row.cityId,
    cityName: row.city.name,
    placeId: row.placeId,
    placeName: row.place?.name ?? row.placeName,
    mode: row.mode,
    category: row.category,
    environment: row.environment,
    floor: row.floor,
    zone: row.zone,
    pillar: row.pillar,
    notes: row.notes,
    latitude: row.latitude,
    longitude: row.longitude,
    locationSource: row.locationSource,
    tariff: mapTariff(row),
    status: row.status,
    startedAt: row.startedAt.toISOString(),
    completedAt: row.completedAt?.toISOString() ?? null,
    reminderAt: row.reminderAt?.toISOString() ?? null,
    finalEstimatedCost: row.finalEstimatedCost,
    photos: row.photos.map(({ id, kind }) => ({ id, kind })),
  };
}
