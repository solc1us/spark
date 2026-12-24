import { Controller, Module, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';

@ApiTags('overview')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller('sessions')
class OverviewController {
  @Get()
  list(): never {
    return pending();
  }
}

@Module({ controllers: [OverviewController] })
export class OverviewModule {}
