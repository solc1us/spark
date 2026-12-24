import { Controller, Module, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';

@ApiTags('parking-detail')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller('sessions')
class ParkingDetailController {
  @Get(':id')
  get(): never {
    return pending();
  }

  @Patch(':id/complete')
  complete(): never {
    return pending();
  }
}

@Module({ controllers: [ParkingDetailController] })
export class ParkingDetailModule {}
