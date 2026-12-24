import { ValidationPipe } from '@nestjs/common';
import { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { ApiError } from './common/api-error';

export function configureApp(app: NestExpressApplication): void {
  app.disable('x-powered-by');
  app.setGlobalPrefix('api');
  app.useBodyParser('json', { limit: '128kb' });
  app.useGlobalPipes(
    new ValidationPipe({
      transform: true,
      whitelist: true,
      exceptionFactory: () =>
        new ApiError(
          422,
          'INVALID_INPUT',
          'Periksa kembali data yang dikirim.',
        ),
    }),
  );

  const swagger = new DocumentBuilder()
    .setTitle('Spark API')
    .setDescription(
      'Phase 1 foundation. Feature endpoints are placeholders for Phase 2.',
    )
    .setVersion('1')
    .addBearerAuth()
    .build();
  SwaggerModule.setup('api/docs', app, () =>
    SwaggerModule.createDocument(app, swagger),
  );
}
