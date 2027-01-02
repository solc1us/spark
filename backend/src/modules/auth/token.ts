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

export function verifyUser(
  config: ConfigService,
  token: string
): string {
  const payload = new JwtService().verify<{
    sub?: unknown;
    exp?: unknown;
  }>(token, {
    secret: jwtSecret(config),
    algorithms: ['HS256']
  });

  if (
    typeof payload.sub !== 'string' ||
    !payload.sub ||
    typeof payload.exp !== 'number'
  ) {
    throw new Error('Invalid token claims');
  }

  return payload.sub;
}