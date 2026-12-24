import { Controller, Module, Post, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiResponse, ApiTags } from '@nestjs/swagger';
import { pending } from '../../common/api-error';
import { Public } from './require-user.guard';

@ApiTags('auth')
@ApiResponse({ status: 501, description: 'Modul belum diimplementasikan.' })
@Controller('auth')
class AuthController {
  @Public(true)
  @Post('register')
  register(): never {
    return pending();
  }

  @Public(true)
  @Post('login')
  login(): never {
    return pending();
  }

  @ApiBearerAuth()
  @Get('me')
  me(): never {
    return pending();
  }
}

@Module({ controllers: [AuthController] })
export class AuthModule {}
