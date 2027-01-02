import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';

import { ApiError } from '../../common/api-error';

export function jwtSecret(config: ConfigService): string {
  const secret = config.get<string>('JWT_SECRET');

  if (!secret || secret.length < 32) {
    throw new ApiError(
      503,
      'SERVICE_UNAVAILABLE',
      'Konfigurasi autentikasi belum siap.'
    );
  }

  return secret;
}

export function signUser(
  config: ConfigService,
  id: string
): string {
  return new JwtService().sign(
    { sub: id },
    {
      secret: jwtSecret(config),
      algorithm: 'HS256',
      expiresIn: '7d'
    }
  );
}