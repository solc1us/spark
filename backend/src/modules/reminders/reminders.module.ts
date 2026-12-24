import { Controller, Module, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';

@ApiTags('reminders')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@ApiBearerAuth()
@Controller('sessions')
class RemindersController {
  @Patch(':id/reminder')
  update(): never {
    return pending();
  }
}

@Module({ controllers: [RemindersController] })
export class RemindersModule {}
