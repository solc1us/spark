import { Injectable, Logger } from '@nestjs/common';
import { ApiError } from '../../common/api-error';
import { PhotoStorage } from '../media/storage';
import type { CreateSessionPayload } from './parking-create-payload';
import {
  ParkingCreateRepository,
  ParkingCreateWorkError,
} from './parking-create.repository';

type PhotoFile = Pick<Express.Multer.File, 'buffer' | 'mimetype'>;
type StoredPhoto = Awaited<ReturnType<PhotoStorage['save']>>;

@Injectable()
export class ParkingCreateService {
  private readonly logger = new Logger(ParkingCreateService.name);

  constructor(
    private readonly photos: PhotoStorage,
    private readonly repository: ParkingCreateRepository,
  ) {}

  async create(
    userId: string,
    payload: CreateSessionPayload,
    vehicleFile: PhotoFile,
    landmarkFile?: PhotoFile,
  ) {
    const saved: StoredPhoto[] = [];
    let vehicle: StoredPhoto;
    let landmark: StoredPhoto | undefined;
    try {
      vehicle = await this.photos.save(vehicleFile, 'vehicle');
      saved.push(vehicle);
      if (vehicle.kind !== 'vehicle')
        throw new Error('Jenis foto tidak sesuai.');
      if (landmarkFile) {
        landmark = await this.photos.save(landmarkFile, 'landmark');
        saved.push(landmark);
        if (landmark.kind !== 'landmark') {
          throw new Error('Jenis foto tidak sesuai.');
        }
      }
    } catch (error) {
      await this.cleanup(saved, error);
      throw error;
    }

    try {
      return await this.repository.create(userId, payload, vehicle, landmark);
    } catch (error) {
      if (error instanceof ParkingCreateWorkError) {
        await this.cleanup(saved, error.original);
        throw error.original;
      }
      this.logger.error(
        `Hasil transaksi tidak diketahui; periksa referensi foto: ${saved
          .map((photo) => photo.storageKey)
          .join(', ')}`,
        error instanceof Error ? error.stack : String(error),
      );
      throw new ApiError(
        503,
        'SAVE_UNCERTAIN',
        'Hasil penyimpanan belum diketahui. Periksa sesi aktif sebelum mencoba lagi.',
      );
    }
  }

  private async cleanup(
    saved: StoredPhoto[],
    original: unknown,
  ): Promise<void> {
    const keys = [...new Set(saved.map((photo) => photo.storageKey))];
    const results = await Promise.allSettled(
      keys.map(async (key) => this.photos.remove(key)),
    );
    const failures = results
      .filter((result) => result.status === 'rejected')
      .map((result) => result.reason);
    if (failures.length > 0) {
      const error = new AggregateError(
        [original, ...failures],
        'Penyimpanan gagal dan sebagian foto gagal dibersihkan.',
      );
      this.logger.error(
        `Gagal membersihkan foto: ${keys.join(', ')}. ${failures.map(String).join('; ')}`,
        error.stack,
      );
      throw error;
    }
  }
}
