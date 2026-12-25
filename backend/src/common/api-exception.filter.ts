import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
} from '@nestjs/common';
import { HttpAdapterHost } from '@nestjs/core';
import { Prisma } from '@prisma/client';
import { ApiError } from './api-error';

@Catch()
export class ApiExceptionFilter implements ExceptionFilter {
  constructor(private readonly adapterHost: HttpAdapterHost) {}

  catch(error: unknown, host: ArgumentsHost): void {
    const failure = this.toApiError(error);
    this.adapterHost.httpAdapter.reply(
      host.switchToHttp().getResponse(),
      { error: { code: failure.code, message: failure.message } },
      failure.getStatus(),
    );
  }

  private toApiError(error: unknown): ApiError {
    if (error instanceof ApiError) return error;

    // The adapter can pass the body-parser error through as a plain error.
    if (typeof error === 'object' && error !== null && 'type' in error) {
      if (error.type === 'entity.too.large') {
        return new ApiError(
          413,
          'PAYLOAD_TOO_LARGE',
          'Ukuran data terlalu besar.',
        );
      }
      if (error.type === 'entity.parse.failed') {
        return new ApiError(
          422,
          'INVALID_INPUT',
          'Periksa kembali data yang dikirim.',
        );
      }
    }
    const status =
      error instanceof HttpException ? error.getStatus() : undefined;
    if (status === 400 || status === 422) {
      return new ApiError(
        422,
        'INVALID_INPUT',
        'Periksa kembali data yang dikirim.',
      );
    }
    if (status === 413) {
      return new ApiError(
        413,
        'PAYLOAD_TOO_LARGE',
        'Ukuran data terlalu besar.',
      );
    }
    if (status === 401) {
      return new ApiError(401, 'UNAUTHORIZED', 'Silakan masuk kembali.');
    }
    if (status === 404) {
      return new ApiError(404, 'NOT_FOUND', 'Data tidak ditemukan.');
    }
    if (status === 403) {
      return new ApiError(403, 'FORBIDDEN', 'Akses ditolak.');
    }
    if (status === 409) {
      return new ApiError(409, 'CONFLICT', 'Terjadi konflik data.');
    }
    if (status === 503) {
      return new ApiError(
        503,
        'SERVICE_UNAVAILABLE',
        'Layanan belum tersedia.',
      );
    }
    if (error instanceof Prisma.PrismaClientKnownRequestError) {
      if (error.code === 'P2002') {
        return new ApiError(409, 'CONFLICT', 'Data sudah tersedia.');
      }
      if (error.code === 'P2025') {
        return new ApiError(404, 'NOT_FOUND', 'Data tidak ditemukan.');
      }
      if (['P1001', 'P1002', 'P1017', 'P2024'].includes(error.code)) {
        return new ApiError(
          503,
          'DATABASE_UNAVAILABLE',
          'Database belum tersedia.',
        );
      }
    }
    if (
      error instanceof Prisma.PrismaClientInitializationError &&
      ['P1001', 'P1002', 'P1017'].includes(error.errorCode ?? '')
    ) {
      return new ApiError(
        503,
        'DATABASE_UNAVAILABLE',
        'Database belum tersedia.',
      );
    }
    return new ApiError(
      500,
      'INTERNAL_ERROR',
      'Proses gagal. Silakan coba lagi.',
    );
  }
}
