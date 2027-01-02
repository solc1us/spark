import {
  Body,
  Controller,
  Get,
  HttpCode,
  Module,
  Post,
  Req
} from '@nestjs/common';

import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { AuthenticatedRequest } from './authenticated-request';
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
  @Get('me')
  async me(@Req() req: AuthenticatedRequest) {
    return { data: await this.auth.me(req.user.id) };
  }
}

@Module({
  controllers: [AuthController],
  providers: [AuthService]
})
export class AuthModule {}