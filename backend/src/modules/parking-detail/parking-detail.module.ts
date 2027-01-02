import { Controller, Get, Module, Param, Patch, Req } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { ApiError, pending } from '../../common/api-error';
import {
  parkingSessionSelect,
  toParkingSessionResponse,
} from '../../common/parking-session-response';
import type { AuthenticatedRequest } from '../auth/authenticated-request';
import { PrismaService } from '../../prisma/prisma.service';

@ApiTags('parking-detail')
@ApiBearerAuth()
@Controller('sessions')
class ParkingDetailController {
  constructor(private readonly prisma: PrismaService) {}

  @ApiResponse({ status: 200, description: 'Detail sesi parkir berhasil dimuat.' })
  @Get(':id')
  async get(
    @Param('id') id: string,
    @Req() request: AuthenticatedRequest,
  ) {
    const session = await this.prisma.parkingSession.findFirst({
      where: {
        id,
        userId: request.user.id,
      },
      select: parkingSessionSelect,
    });

    if (session == null) {
      throw new ApiError(
        404,
        'NOT_FOUND',
        'Sesi parkir tidak ditemukan.',
      );
    }

    return {
      data: toParkingSessionResponse(session),
    };
  }

  @ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
  @Patch(':id/complete')
  complete(): never {
    return pending();
  }
}

@Module({ controllers: [ParkingDetailController] })
export class ParkingDetailModule {}