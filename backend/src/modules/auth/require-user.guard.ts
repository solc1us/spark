import {
  CanActivate,
  ExecutionContext,
  Injectable
} from '@nestjs/common';

import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';

import { ApiError } from '../../common/api-error';
import type { AuthenticatedRequest } from './authenticated-request';
import { verifyUser } from './token';

export const Public = Reflector.createDecorator<boolean>();

@Injectable()
export class RequireUserGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly config: ConfigService
  ) {}

  canActivate(context: ExecutionContext): boolean {
    if (this.reflector.get(Public, context.getHandler())) {
      return true;
    }

    const req = context
      .switchToHttp()
      .getRequest<AuthenticatedRequest>();

    const match = /^Bearer ([^\s]+)$/i.exec(
      req.headers.authorization ?? ''
    );

    if (match) {
      try {
        req.user = {
          id: verifyUser(this.config, match[1])
        };

        return true;
      } catch {
        // Do not expose verification details to the client.
      }
    }

    throw new ApiError(
      401,
      'UNAUTHORIZED',
      'Silakan masuk kembali.'
    );
  }
}