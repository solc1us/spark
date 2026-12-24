import { Controller, Module, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';

@ApiTags('catalog')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller()
class CatalogController {
  @Get('cities')
  cities(): never {
    return pending();
  }

  @Get('places')
  places(): never {
    return pending();
  }
}

@Module({ controllers: [CatalogController] })
export class CatalogModule {}
