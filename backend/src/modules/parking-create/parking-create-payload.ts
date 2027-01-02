import { ApiError } from '../../common/api-error';
import type { Tariff } from '../../common/tariff';

export type CreateSessionPayload = {
  vehicleId: string;
  cityId: string;
  mode: 'free' | 'structured';
  category: 'mall' | 'event' | 'other' | null;
  placeId: string | null;
  placeName: string | null;
  environment: 'indoor' | 'outdoor';
  floor: string | null;
  zone: string | null;
  pillar: string | null;
  notes: string | null;
  latitude: number;
  longitude: number;
  locationSource: 'gps' | 'manual';
  tariff: Tariff;
  reminderMinutes: number | null;
};

function invalid(): never {
  throw new ApiError(422, 'INVALID_INPUT', 'Data parkir tidak valid.');
}

function record(value: unknown): Record<string, unknown> {
  if (value === null || typeof value !== 'object' || Array.isArray(value)) {
    return invalid();
  }
  return value as Record<string, unknown>;
}

function requiredText(value: unknown): string {
  if (typeof value !== 'string' || value.trim().length === 0) return invalid();
  return value;
}

function optionalText(value: unknown): string | null {
  if (value == null) return null;
  if (typeof value !== 'string') return invalid();
  return value;
}

function coordinate(value: unknown, limit: number): number {
  if (
    typeof value !== 'number' ||
    !Number.isFinite(value) ||
    value < -limit ||
    value > limit
  ) {
    return invalid();
  }
  return value;
}

function amount(value: unknown): number {
  if (
    typeof value !== 'number' ||
    !Number.isInteger(value) ||
    value < 0 ||
    value > 2147483647
  ) {
    return invalid();
  }
  return value;
}

function parseTariff(value: unknown): Tariff {
  const tariff = record(value);
  switch (tariff.type) {
    case 'free':
      if (
        tariff.flatFee != null ||
        tariff.firstHour != null ||
        tariff.nextHour != null ||
        tariff.maxPerSession != null
      ) {
        return invalid();
      }
      return { type: 'free' };
    case 'flat':
      if (
        tariff.firstHour != null ||
        tariff.nextHour != null ||
        tariff.maxPerSession != null
      ) {
        return invalid();
      }
      return { type: 'flat', flatFee: amount(tariff.flatFee) };
    case 'hourly': {
      if (tariff.flatFee != null) return invalid();
      const max = tariff.maxPerSession;
      return {
        type: 'hourly',
        firstHour: amount(tariff.firstHour),
        nextHour: amount(tariff.nextHour),
        ...(max == null ? {} : { maxPerSession: amount(max) }),
      };
    }
    default:
      return invalid();
  }
}

export function parseCreateSessionPayload(raw: unknown): CreateSessionPayload {
  if (typeof raw !== 'string') return invalid();
  let decoded: unknown;
  try {
    decoded = JSON.parse(raw) as unknown;
  } catch (error) {
    if (error instanceof SyntaxError) return invalid();
    throw error;
  }
  const data = record(decoded);
  const vehicleId = requiredText(data.vehicleId);
  const cityId = requiredText(data.cityId);
  const mode = data.mode;
  const category = data.category ?? null;
  if (
    category !== null &&
    category !== 'mall' &&
    category !== 'event' &&
    category !== 'other'
  ) {
    return invalid();
  }
  const placeId = optionalText(data.placeId);
  const placeName = optionalText(data.placeName);

  if (mode === 'free') {
    if (category !== null || placeId !== null) return invalid();
  } else if (mode === 'structured') {
    if (category === 'mall') {
      requiredText(placeId);
    } else if (category === 'event' || category === 'other') {
      if (placeId !== null) return invalid();
      requiredText(placeName);
    } else {
      return invalid();
    }
  } else {
    return invalid();
  }

  const environment = data.environment;
  if (environment !== 'indoor' && environment !== 'outdoor') return invalid();
  const locationSource = data.locationSource;
  if (locationSource !== 'gps' && locationSource !== 'manual') return invalid();
  const reminderMinutes = data.reminderMinutes ?? null;
  if (
    reminderMinutes !== null &&
    (typeof reminderMinutes !== 'number' ||
      !Number.isSafeInteger(reminderMinutes) ||
      reminderMinutes <= 0 ||
      !Number.isFinite(
        new Date(Date.now() + reminderMinutes * 60000).getTime(),
      ))
  ) {
    return invalid();
  }

  return {
    vehicleId,
    cityId,
    mode,
    category,
    placeId,
    placeName,
    environment,
    floor: optionalText(data.floor),
    zone: optionalText(data.zone),
    pillar: optionalText(data.pillar),
    notes: optionalText(data.notes),
    latitude: coordinate(data.latitude, 90),
    longitude: coordinate(data.longitude, 180),
    locationSource,
    tariff: parseTariff(data.tariff),
    reminderMinutes,
  };
}
