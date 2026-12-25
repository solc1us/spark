import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { CanActivate } from '@nestjs/common';
import { NestExpressApplication } from '@nestjs/platform-express';
import { Test, type TestingModuleBuilder } from '@nestjs/testing';
import request from 'supertest';
import { configureApp } from '../../src/configure-app';
import type { AuthenticatedRequest } from '../../src/modules/auth/authenticated-request';
import { RequireUserGuard } from '../../src/modules/auth/require-user.guard';
import { PrismaService } from '../../src/prisma/prisma.service';

export const { operations } = JSON.parse(
  readFileSync(
    resolve(__dirname, '../../../docs/contracts/examples.json'),
    'utf8',
  ),
) as { operations: Record<string, { response: object }> };

export function testIdentity(id: string): CanActivate {
  return {
    canActivate(context) {
      const req = context.switchToHttp().getRequest<AuthenticatedRequest>();
      req.user = { id };
      return true;
    },
  };
}

export async function buildTestApp({
  userId,
  controllers = [],
  override,
}: {
  userId?: string;
  controllers?: Parameters<typeof Test.createTestingModule>[0]['controllers'];
  override?: (builder: TestingModuleBuilder) => void;
} = {}) {
  // ConfigModule requires a URL; tests replace Prisma and never connect.
  process.env.DATABASE_URL ??= 'postgresql://unused@127.0.0.1/spark_unit';
  const { AppModule } = await import('../../src/app.module');
  const query = jest.fn().mockResolvedValue([{ ok: 1 }]);
  const builder = Test.createTestingModule({
    imports: [AppModule],
    controllers,
  })
    .overrideProvider(PrismaService)
    .useValue({ $queryRaw: query });
  if (userId !== undefined) {
    builder.overrideProvider(RequireUserGuard).useValue(testIdentity(userId));
  }
  override?.(builder);
  const module = await builder.compile();
  const app = module.createNestApplication<NestExpressApplication>();
  configureApp(app);
  await app.init();
  return { app, query };
}

export function callOperation(app: NestExpressApplication, operation: string) {
  const [verb, path] = operation.split(' ');
  const method = verb.toLowerCase() as 'get' | 'post' | 'patch';
  return request(app.getHttpServer())[method](
    '/api' + path.replace(':id', 's1'),
  );
}

export async function expectPending(
  app: NestExpressApplication,
  operation: string,
) {
  await callOperation(app, operation).expect(501, {
    error: {
      code: 'NOT_IMPLEMENTED',
      message: 'Modul belum diimplementasikan.',
    },
  });
}
