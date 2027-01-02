import { Injectable } from '@nestjs/common';
import { ApiError } from '../../common/api-error';
import {
  parkingSessionSelect,
  toParkingSessionResponse,
} from '../../common/parking-session-response';
import { PrismaService } from '../../prisma/prisma.service';
import type { PhotoStorage } from '../media/storage';
import type { CreateSessionPayload } from './parking-create-payload';
import { validateCreateReferences } from './parking-create-references';

type StoredPhoto = Awaited<ReturnType<PhotoStorage['save']>>;

export class ParkingCreateWorkError extends Error {
  constructor(readonly original: unknown) {
    super('Pembuatan sesi gagal sebelum transaksi selesai.', {
      cause: original,
    });
  }
}

@Injectable()
export class ParkingCreateRepository {
  constructor(private readonly prisma: PrismaService) {}

  async create(
    userId: string,
    payload: CreateSessionPayload,
    vehiclePhoto: StoredPhoto,
    landmarkPhoto?: StoredPhoto,
  ) {
    if (
      vehiclePhoto.kind !== 'vehicle' ||
      (landmarkPhoto && landmarkPhoto.kind !== 'landmark')
    ) {
      throw new Error('Jenis foto parkir tidak sesuai.');
    }

    return this.prisma.$transaction(async (tx) => {
      try {
        await validateCreateReferences(tx, userId, payload);
        const startedAt = new Date();
        const reminderAt =
          payload.reminderMinutes === null
            ? null
            : new Date(startedAt.getTime() + payload.reminderMinutes * 60000);
        if (reminderAt !== null && !Number.isFinite(reminderAt.getTime())) {
          throw new ApiError(
            422,
            'INVALID_INPUT',
            'Durasi pengingat tidak valid.',
          );
        }

        const tariff = payload.tariff;
        const row = await tx.parkingSession.create({
          data: {
            userId,
            vehicleId: payload.vehicleId,
            cityId: payload.cityId,
            mode: payload.mode,
            category: payload.category,
            placeId: payload.placeId,
            placeName: payload.category === 'mall' ? null : payload.placeName,
            environment: payload.environment,
            floor: payload.floor,
            zone: payload.zone,
            pillar: payload.pillar,
            notes: payload.notes,
            latitude: payload.latitude,
            longitude: payload.longitude,
            locationSource: payload.locationSource,
            tariffType: tariff.type,
            ...(tariff.type === 'flat' ? { flatFee: tariff.flatFee } : {}),
            ...(tariff.type === 'hourly'
              ? {
                  firstHour: tariff.firstHour,
                  nextHour: tariff.nextHour,
                  maxPerSession: tariff.maxPerSession ?? null,
                }
              : {}),
            startedAt,
            reminderAt,
            photos: {
              create: landmarkPhoto
                ? [vehiclePhoto, landmarkPhoto]
                : [vehiclePhoto],
            },
          },
          select: parkingSessionSelect,
        });
        return toParkingSessionResponse(row);
      } catch (error) {
        throw new ParkingCreateWorkError(error);
      }
    });
  }
}
