import { Injectable, Module } from '@nestjs/common';
import { pending } from '../../common/api-error';

type Tariff =
  | { type: 'free' }
  | { type: 'flat'; flatFee: number }
  | {
      type: 'hourly';
      firstHour: number;
      nextHour: number;
      maxPerSession?: number;
    };

@Injectable()
export class TariffService {
  calculateCost(_tariff: Tariff, _elapsedSeconds: number): number {
    return pending();
  }
}

@Module({ providers: [TariffService], exports: [TariffService] })
export class TariffModule {}
