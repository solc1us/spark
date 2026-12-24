import { HttpException } from '@nestjs/common';

export class ApiError extends HttpException {
  constructor(
    status: number,
    readonly code: string,
    message: string,
  ) {
    super(message, status);
  }
}

export function pending(): never {
  throw new ApiError(501, 'NOT_IMPLEMENTED', 'Modul belum diimplementasikan.');
}
