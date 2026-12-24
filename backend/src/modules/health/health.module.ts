import { Controller, Get, Module } from '@nestjs/common';
import {
  ApiOkResponse,
  ApiServiceUnavailableResponse,
  ApiTags,
} from '@nestjs/swagger';
import { ApiError } from '../../common/api-error';
import { PrismaService } from '../../prisma/prisma.service';
import { Public } from '../auth/require-user.guard';

@ApiTags('health')
@Controller('health')
class HealthController {
  constructor(private readonly prisma: PrismaService) {}

  @Public(true)
  @Get()
  @ApiOkResponse({ schema: { example: { data: { database: 'ok' } } } })
  @ApiServiceUnavailableResponse({ description: 'Database belum tersedia.' })
  async check() {
    try {
      await this.prisma.$queryRaw`SELECT 1`;
      return { data: { database: 'ok' } };
    } catch {
      throw new ApiError(
        503,
        'DATABASE_UNAVAILABLE',
        'Database belum tersedia.',
      );
    }
  }
}

@Module({ controllers: [HealthController] })
export class HealthModule {}
