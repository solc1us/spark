import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { APP_FILTER, APP_GUARD } from '@nestjs/core';
import { ApiExceptionFilter } from './common/api-exception.filter';
import { validateEnvironment } from './config/environment';
import { RequireUserGuard } from './modules/auth/require-user.guard';
import { PrismaModule } from './prisma/prisma.module';
import { HealthModule } from './modules/health/health.module';
import { AuthModule } from './modules/auth/auth.module';
import { VehiclesModule } from './modules/vehicles/vehicles.module';
import { CatalogModule } from './modules/catalog/catalog.module';
import { MediaModule } from './modules/media/media.module';
import { ParkingCreateModule } from './modules/parking-create/parking-create.module';
import { ParkingDetailModule } from './modules/parking-detail/parking-detail.module';
import { RemindersModule } from './modules/reminders/reminders.module';
import { OverviewModule } from './modules/overview/overview.module';
import { StatisticsModule } from './modules/statistics/statistics.module';
import { TariffModule } from './modules/tariff/tariff.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true, validate: validateEnvironment }),
    PrismaModule,
    HealthModule,
    AuthModule,
    VehiclesModule,
    CatalogModule,
    MediaModule,
    ParkingCreateModule,
    ParkingDetailModule,
    RemindersModule,
    OverviewModule,
    StatisticsModule,
    TariffModule,
  ],
  providers: [
    RequireUserGuard,
    { provide: APP_GUARD, useExisting: RequireUserGuard },
    { provide: APP_FILTER, useClass: ApiExceptionFilter },
  ],
})
export class AppModule {}
