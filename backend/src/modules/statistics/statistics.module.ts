import { Controller, Module, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';

@ApiTags('statistics')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller('statistics')
class StatisticsController {
  @Get()
  get(): never {
    return pending();
  }
}

@Module({ controllers: [StatisticsController] })
export class StatisticsModule {}
