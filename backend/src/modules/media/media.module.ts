import { Controller, Module, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';
import { PhotoStorage } from './storage';

@ApiTags('media')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller('photos')
class MediaController {
  @Get(':id')
  get(): never {
    return pending();
  }
}

@Module({
  controllers: [MediaController],
  providers: [PhotoStorage],
  exports: [PhotoStorage],
})
export class MediaModule {}
