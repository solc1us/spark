import {
  BadRequestException,
  Body,
  Controller,
  Module,
  Post,
  Req,
  UploadedFiles,
  UseInterceptors,
  type CallHandler,
  type ExecutionContext,
  type NestInterceptor,
} from '@nestjs/common';
import { FileFieldsInterceptor } from '@nestjs/platform-express';
import {
  ApiBearerAuth,
  ApiBody,
  ApiConsumes,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import { catchError, throwError } from 'rxjs';
import { ApiError } from '../../common/api-error';
import type { AuthenticatedRequest } from '../auth/authenticated-request';
import { MediaModule } from '../media/media.module';
import { parseCreateSessionPayload } from './parking-create-payload';
import { ParkingCreateRepository } from './parking-create.repository';
import { ParkingCreateService } from './parking-create.service';

type ParkingPhotos = {
  vehiclePhoto?: Express.Multer.File[];
  landmarkPhoto?: Express.Multer.File[];
};

const maxPhotoBytes = 10 * 1024 * 1024;
const maxPayloadBytes = 128 * 1024;

class MultipartLimitInterceptor implements NestInterceptor {
  intercept(_context: ExecutionContext, next: CallHandler) {
    return next.handle().pipe(
      catchError((error: unknown) => {
        if (
          error instanceof BadRequestException &&
          error.message.startsWith('Field value too long')
        ) {
          return throwError(
            () =>
              new ApiError(
                413,
                'PAYLOAD_TOO_LARGE',
                'Ukuran data terlalu besar.',
              ),
          );
        }
        return throwError(() => error);
      }),
    );
  }
}

function isSupportedPhoto(file: Express.Multer.File): boolean {
  const data = file.buffer;
  if (file.mimetype === 'image/jpeg') {
    return (
      data.length >= 3 &&
      data.subarray(0, 3).equals(Buffer.from('ffd8ff', 'hex'))
    );
  }
  if (file.mimetype === 'image/png') {
    return (
      data.length >= 8 &&
      data.subarray(0, 8).equals(Buffer.from('89504e470d0a1a0a', 'hex'))
    );
  }
  if (file.mimetype === 'image/webp') {
    return (
      data.length >= 12 &&
      data.toString('ascii', 0, 4) === 'RIFF' &&
      data.toString('ascii', 8, 12) === 'WEBP'
    );
  }
  return false;
}

@ApiTags('parking-create')
@ApiBearerAuth()
@Controller('sessions')
class ParkingCreateController {
  constructor(private readonly service: ParkingCreateService) {}

  @Post()
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      required: ['payload', 'vehiclePhoto'],
      properties: {
        payload: { type: 'string' },
        vehiclePhoto: { type: 'string', format: 'binary' },
        landmarkPhoto: { type: 'string', format: 'binary' },
      },
    },
  })
  @ApiResponse({ status: 201, description: 'Sesi parkir berhasil dibuat.' })
  @UseInterceptors(
    new MultipartLimitInterceptor(),
    FileFieldsInterceptor(
      [
        { name: 'vehiclePhoto', maxCount: 1 },
        { name: 'landmarkPhoto', maxCount: 1 },
      ],
      {
        limits: {
          fileSize: maxPhotoBytes + 1,
          fieldSize: maxPayloadBytes + 1,
          fields: 1,
          files: 2,
        },
      },
    ),
  )
  async create(
    @Req() req: AuthenticatedRequest,
    @Body('payload') rawPayload: unknown,
    @UploadedFiles() files?: ParkingPhotos,
  ) {
    if (
      typeof rawPayload === 'string' &&
      Buffer.byteLength(rawPayload, 'utf8') > maxPayloadBytes
    ) {
      throw new ApiError(
        413,
        'PAYLOAD_TOO_LARGE',
        'Ukuran data terlalu besar.',
      );
    }
    const payload = parseCreateSessionPayload(rawPayload);
    const vehiclePhoto = files?.vehiclePhoto?.[0];
    const landmarkPhoto = files?.landmarkPhoto?.[0];
    if (
      (vehiclePhoto && vehiclePhoto.buffer.length > maxPhotoBytes) ||
      (landmarkPhoto && landmarkPhoto.buffer.length > maxPhotoBytes)
    ) {
      throw new ApiError(
        413,
        'PAYLOAD_TOO_LARGE',
        'Ukuran data terlalu besar.',
      );
    }
    if (
      !vehiclePhoto ||
      !isSupportedPhoto(vehiclePhoto) ||
      (landmarkPhoto && !isSupportedPhoto(landmarkPhoto))
    ) {
      throw new ApiError(
        422,
        'INVALID_INPUT',
        'Foto kendaraan wajib diisi; foto harus berupa JPEG, PNG, atau WebP.',
      );
    }

    return {
      data: await this.service.create(
        req.user.id,
        payload,
        vehiclePhoto,
        landmarkPhoto,
      ),
    };
  }
}

@Module({
  imports: [MediaModule],
  controllers: [ParkingCreateController],
  providers: [ParkingCreateService, ParkingCreateRepository],
})
export class ParkingCreateModule {}
