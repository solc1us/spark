import { Controller, Module, Get, Post, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';

@ApiTags('vehicles')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller('vehicles')
class VehiclesController {
  @Get()
  list(): never {
    return pending();
  }

  @Post()
  create(): never {
    return pending();
  }

  @Get(':id')
  get(): never {
    return pending();
  }

  @Patch(':id')
  update(): never {
    return pending();
  }
}

@Module({ controllers: [VehiclesController] })
export class VehiclesModule {}
