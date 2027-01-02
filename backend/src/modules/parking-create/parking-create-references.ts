import type { Prisma } from '@prisma/client';
import { ApiError } from '../../common/api-error';
import type { CreateSessionPayload } from './parking-create-payload';

// Keep this check and the session insert in the same transaction.
export async function validateCreateReferences(
  tx: Prisma.TransactionClient,
  userId: string,
  payload: CreateSessionPayload,
): Promise<void> {
  const vehicles = await tx.$queryRaw<{ archivedAt: Date | null }[]>`
    SELECT archived_at AS "archivedAt"
    FROM vehicles
    WHERE id = ${payload.vehicleId} AND user_id = ${userId}
    FOR UPDATE
  `;
  const vehicle = vehicles[0];
  if (!vehicle) {
    throw new ApiError(404, 'NOT_FOUND', 'Kendaraan tidak ditemukan.');
  }
  if (vehicle.archivedAt !== null) {
    throw new ApiError(409, 'CONFLICT', 'Kendaraan sudah diarsipkan.');
  }
  const active = await tx.parkingSession.count({
    where: { userId, vehicleId: payload.vehicleId, status: 'active' },
  });
  if (active > 0) {
    throw new ApiError(409, 'CONFLICT', 'Kendaraan sudah memiliki sesi aktif.');
  }
  const city = await tx.city.count({ where: { id: payload.cityId } });
  if (city === 0) {
    throw new ApiError(422, 'INVALID_INPUT', 'Kota tidak tersedia.');
  }
  if (payload.placeId !== null) {
    const mall = await tx.parkingPlace.count({
      where: { id: payload.placeId, cityId: payload.cityId, category: 'mall' },
    });
    if (mall === 0) {
      throw new ApiError(
        422,
        'INVALID_INPUT',
        'Mall tidak tersedia di kota yang dipilih.',
      );
    }
  }
}
