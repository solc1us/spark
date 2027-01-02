import {
  Body,
  Controller,
  Get,
  HttpCode,
  Module,
  Post
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiResponse,
  ApiTags
} from '@nestjs/swagger';

import { pending } from '../../common/api-error';
import { LoginDto, RegisterDto } from './auth.dto';
import { AuthService } from './auth.service';
import { Public } from './require-user.guard';

@ApiTags('auth')
@Controller('auth')
class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Public(true)
  @Post('register')
  async register(@Body() body: RegisterDto) {
    return { data: await this.auth.register(body) };
  }

  @Public(true)
  @HttpCode(200)
  @Post('login')
  async login(@Body() body: LoginDto) {
    return { data: await this.auth.login(body) };
  }

  @ApiBearerAuth()
  @ApiResponse({
    status: 501,
    description: 'Modul belum diimplementasikan.'
  })
  @Get('me')
  me(): never {
    return pending();
  }
}

@Module({
  controllers: [AuthController],
  providers: [AuthService]
})
export class AuthModule {}