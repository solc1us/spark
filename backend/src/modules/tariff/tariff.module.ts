import { Injectable, Module } from '@nestjs/common';

import type { Tariff } from '../../common/tariff';

@Injectable()
export class TariffService {
  calculateCost(tariff: Tariff, elapsedSeconds: number): number {
    const amount = (value: number, name: string): number => {
      if (!Number.isSafeInteger(value) || value < 0) {
        throw new RangeError(`${name} harus berupa bilangan bulat nonnegatif.`);
      }
      return value;
    };

    amount(elapsedSeconds, 'elapsedSeconds');
    switch (tariff.type) {
      case 'free':
        return 0;
      case 'flat':
        return amount(tariff.flatFee, 'flatFee');
      case 'hourly': {
        const firstHour = amount(tariff.firstHour, 'firstHour');
        const nextHour = amount(tariff.nextHour, 'nextHour');
        const cap =
          tariff.maxPerSession === undefined
            ? undefined
            : amount(tariff.maxPerSession, 'maxPerSession');
        const additionalHours = Math.ceil(
          Math.max(0, elapsedSeconds - 3600) / 3600,
        );
        const cost = firstHour + additionalHours * nextHour;
        const result = cap === undefined ? cost : Math.min(cost, cap);
        return amount(result, 'cost');
      }
      default:
        throw new RangeError('Tarif tidak dikenali.');
    }
  }
}

@Module({ providers: [TariffService], exports: [TariffService] })
export class TariffModule {}
