import { Controller, Module, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { ApiError } from '../../common/api-error';
import { PrismaService } from '../../prisma/prisma.service';

@ApiTags('catalog')
@ApiResponse({ status: 200, description: 'Katalog berhasil dimuat.' })
@ApiBearerAuth()
@Controller()
class CatalogController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('cities')
  async cities() {
    const data = await this.prisma.city.findMany({
      select: { id: true, name: true, latitude: true, longitude: true },
      orderBy: { name: 'asc' },
    });
    return { data };
  }

  @Get('places')
  async places(@Query('cityId') cityId: unknown) {
    if (typeof cityId !== 'string' || cityId.trim().length === 0) {
      throw new ApiError(422, 'INVALID_INPUT', 'Pilih kota terlebih dahulu.');
    }

    const data = await this.prisma.parkingPlace.findMany({
      where: { cityId: cityId.trim(), category: 'mall' },
      select: {
        id: true,
        name: true,
        cityId: true,
        category: true,
        latitude: true,
        longitude: true,
      },
      orderBy: { name: 'asc' },
    });
    return { data };
  }
}

@Module({ controllers: [CatalogController] })
export class CatalogModule {}
