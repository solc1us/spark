import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { ApiError } from '../../common/api-error';

export const Public = Reflector.createDecorator<boolean>();

@Injectable()
export class RequireUserGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    if (this.reflector.get(Public, context.getHandler())) return true;

    // Phase 2 will verify the bearer token and attach the verified identity.
    throw new ApiError(401, 'UNAUTHORIZED', 'Silakan masuk kembali.');
  }
}
