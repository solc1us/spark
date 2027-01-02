import { Controller, Get, Module, Param, Patch, Req } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { ApiError } from '../../common/api-error';
import {
  parkingSessionSelect,
  toParkingSessionResponse,
} from '../../common/parking-session-response';
import type { AuthenticatedRequest } from '../auth/authenticated-request';
import { PrismaService } from '../../prisma/prisma.service';
import { TariffModule, TariffService } from '../tariff/tariff.module';

@ApiTags('parking-detail')
@ApiBearerAuth()
@Controller('sessions')
class ParkingDetailController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly tariffs: TariffService,
  ) {}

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

  @ApiResponse({ status: 200, description: 'Sesi parkir berhasil diselesaikan.' })
  @Patch(':id/complete')
  async complete(
    @Param('id') id: string,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.prisma.$transaction(async (tx) => {
      const session = await tx.parkingSession.findFirst({
        where: { id, userId: request.user.id },
        select: parkingSessionSelect,
      });

      if (session == null) {
        throw new ApiError(404, 'NOT_FOUND', 'Sesi parkir tidak ditemukan.');
      }

      if (session.status === 'completed') {
        return { data: toParkingSessionResponse(session) };
      }

      const completedAt = new Date();
      const elapsedSeconds = Math.max(
        0,
        Math.floor((completedAt.getTime() - session.startedAt.getTime()) / 1000),
      );
      const tariff = toParkingSessionResponse(session).tariff;
      const finalEstimatedCost = this.tariffs.calculateCost(
        tariff,
        elapsedSeconds,
      );

      await tx.parkingSession.updateMany({
        where: { id, userId: request.user.id, status: 'active' },
        data: {
          status: 'completed',
          completedAt,
          finalEstimatedCost,
          reminderAt: null,
        },
      });

      const completed = await tx.parkingSession.findFirst({
        where: { id, userId: request.user.id },
        select: parkingSessionSelect,
      });

      if (completed == null) {
        throw new ApiError(404, 'NOT_FOUND', 'Sesi parkir tidak ditemukan.');
      }

      return { data: toParkingSessionResponse(completed) };
    });
  }
}

@Module({ imports: [TariffModule], controllers: [ParkingDetailController] })
export class ParkingDetailModule {}
