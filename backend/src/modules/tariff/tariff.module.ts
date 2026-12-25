import { Injectable, Module } from '@nestjs/common';
import { pending } from '../../common/api-error';

import type { Tariff } from '../../common/tariff';

@Injectable()
export class TariffService {
  calculateCost(_tariff: Tariff, _elapsedSeconds: number): number {
    return pending();
  }
}

@Module({ providers: [TariffService], exports: [TariffService] })
export class TariffModule {}
