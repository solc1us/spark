import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import bcrypt from 'bcryptjs';

import { ApiError } from '../../common/api-error';
import { PrismaService } from '../../prisma/prisma.service';
import { LoginDto, RegisterDto } from './auth.dto';
import { jwtSecret, signUser } from './token';

const userSelect = {
  id: true,
  name: true,
  email: true
} as const;

@Injectable()
export class AuthService {
  constructor(
    private readonly db: PrismaService,
    private readonly config: ConfigService
  ) {}

  async register(input: RegisterDto) {
    if (
      input.password.length < 8 ||
      Buffer.byteLength(input.password, 'utf8') > 72
    ) {
      throw new ApiError(
        422,
        'INVALID_INPUT',
        'Password minimal 8 karakter dan maksimal 72 byte.'
      );
    }

    jwtSecret(this.config);

    const passwordHash = await bcrypt.hash(input.password, 12);

    const user = await this.db.user.create({
      data: {
        name: input.name,
        email: input.email,
        passwordHash
      },
      select: userSelect
    });

    return {
      user,
      token: signUser(this.config, user.id)
    };
  }

  async login(input: LoginDto) {
    const row = await this.db.user.findUnique({
      where: { email: input.email },
      select: {
        ...userSelect,
        passwordHash: true
      }
    });

    if (
      Buffer.byteLength(input.password, 'utf8') > 72 ||
      !row ||
      !(await bcrypt.compare(input.password, row.passwordHash))
    ) {
      throw new ApiError(
        401,
        'UNAUTHORIZED',
        'Email atau password salah.'
      );
    }

    const user = {
      id: row.id,
      name: row.name,
      email: row.email
    };

    return {
      user,
      token: signUser(this.config, user.id)
    };
  }

  async me(id: string) {
    const user = await this.db.user.findUnique({
      where: { id },
      select: userSelect
    });

    if (!user) {
      throw new ApiError(
        401,
        'UNAUTHORIZED',
        'Silakan masuk kembali.'
      );
    }

    return user;
  }
}