import { Controller, Module, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';

@ApiTags('parking-create')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller('sessions')
class ParkingCreateController {
  @Post()
  create(): never {
    return pending();
  }
}

@Module({ controllers: [ParkingCreateController] })
export class ParkingCreateModule {}
