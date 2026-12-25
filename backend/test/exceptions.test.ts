import {
  BadRequestException,
  Body,
  ConflictException,
  Controller,
  ForbiddenException,
  Get,
  InternalServerErrorException,
  NotFoundException,
  Param,
  PayloadTooLargeException,
  Post,
  Req,
  ServiceUnavailableException,
  UnauthorizedException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { IsString } from 'class-validator';
import request from 'supertest';
import { ApiError } from '../src/common/api-error';
import type { AuthenticatedRequest } from '../src/modules/auth/authenticated-request';
import { Public } from '../src/modules/auth/require-user.guard';
import { buildTestApp } from './support/app';

const prismaError = (code: string) =>
  new Prisma.PrismaClientKnownRequestError('private detail', {
    code,
    clientVersion: 'test',
    meta: { target: 'private column' },
  });
const cases = {
  bad: [new BadRequestException('private detail'), 422, 'INVALID_INPUT'],
  unauthorized: [new UnauthorizedException(), 401, 'UNAUTHORIZED'],
  forbidden: [new ForbiddenException(), 403, 'FORBIDDEN'],
  missing: [new NotFoundException(), 404, 'NOT_FOUND'],
  conflict: [new ConflictException(), 409, 'CONFLICT'],
  large: [new PayloadTooLargeException(), 413, 'PAYLOAD_TOO_LARGE'],
  invalid: [new UnprocessableEntityException(), 422, 'INVALID_INPUT'],
  internal: [
    new InternalServerErrorException('private detail'),
    500,
    'INTERNAL_ERROR',
  ],
  unavailable: [
    new ServiceUnavailableException('private detail'),
    503,
    'SERVICE_UNAVAILABLE',
  ],
  duplicate: [prismaError('P2002'), 409, 'CONFLICT'],
  absent: [prismaError('P2025'), 404, 'NOT_FOUND'],
  timeout: [prismaError('P2024'), 503, 'DATABASE_UNAVAILABLE'],
  foreignKey: [prismaError('P2003'), 500, 'INTERNAL_ERROR'],
  unknown: [new Error('private detail'), 500, 'INTERNAL_ERROR'],
  custom: [
    new ApiError(409, 'ACTIVE_SESSION_EXISTS', 'Kendaraan masih diparkir.'),
    409,
    'ACTIVE_SESSION_EXISTS',
  ],
} as const;

class ProbeDto {
  @IsString()
  label!: string;
}

@Controller('foundation-probe')
class ProbeController {
  @Public(true)
  @Get('error/:key')
  fail(@Param('key') key: keyof typeof cases): never {
    throw cases[key][0];
  }

  @Public(true)
  @Post('validation')
  validate(@Body() body: ProbeDto) {
    return body;
  }

  @Get('identity')
  identity(@Req() req: AuthenticatedRequest) {
    return req.user;
  }
}

let fixture: Awaited<ReturnType<typeof buildTestApp>>;
beforeAll(async () => {
  fixture = await buildTestApp({ controllers: [ProbeController] });
});
afterAll(async () => {
  await fixture?.app.close();
});

test.each(Object.entries(cases))(
  'maps %s without leaking details',
  async (key, [, status, code]) => {
    const res = await request(fixture.app.getHttpServer())
      .get(`/api/foundation-probe/error/${key}`)
      .expect(status);
    expect(res.body).toEqual({ error: { code, message: expect.any(String) } });
    expect(res.text).not.toMatch(/private detail|private column/);
    if (key === 'custom')
      expect(res.body.error.message).toBe('Kendaraan masih diparkir.');
  },
);

test('global DTO validation converts errors to 422 and strips unknown fields', async () => {
  const server = request(fixture.app.getHttpServer());
  const res = await server
    .post('/api/foundation-probe/validation')
    .send({ label: 42 })
    .expect(422);
  expect(res.body.error.code).toBe('INVALID_INPUT');
  await server
    .post('/api/foundation-probe/validation')
    .send({ label: 'ok', ignored: true })
    .expect(201, { label: 'ok' });
});

test.each(['u1', 'u2'])(
  'test guard supplies typed identity %s',
  async (userId) => {
    const { app } = await buildTestApp({
      userId,
      controllers: [ProbeController],
    });
    try {
      await request(app.getHttpServer())
        .get('/api/foundation-probe/identity')
        .expect(200, { id: userId });
    } finally {
      await app.close();
    }
  },
);

test('no override runs the actual guard', async () => {
  await request(fixture.app.getHttpServer())
    .get('/api/foundation-probe/identity')
    .expect(401);
});
