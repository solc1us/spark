import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import type { CalculateCost, Tariff } from '../src/common/tariff';
import { PhotoStorage } from '../src/modules/media/storage';
import { TariffService } from '../src/modules/tariff/tariff.module';
import { buildTestApp } from './support/app';

const cases = JSON.parse(
  readFileSync(
    resolve(__dirname, '../../docs/contracts/tariff-cases.json'),
    'utf8',
  ),
) as {
  name: string;
  tariff: Tariff;
  elapsedSeconds: number;
  expectedRupiah: number;
}[];

test('shared tariff fixtures contain all Phase 2 boundary inputs in integer units', () => {
  expect(cases.map(({ elapsedSeconds }) => elapsedSeconds)).toEqual([
    10800, 10800, 0, 3600, 3601, 7200, 9300, 36000,
  ]);
  expect(cases.map(({ expectedRupiah }) => expectedRupiah)).toEqual([
    0, 7000, 5000, 5000, 9000, 9000, 13000, 30000,
  ]);
  expect(new Set(cases.map(({ tariff }) => tariff.type))).toEqual(
    new Set(['free', 'flat', 'hourly']),
  );
});

describe('TariffService', () => {
  const service = new TariffService();

  test.each(cases)('$name', ({ tariff, elapsedSeconds, expectedRupiah }) => {
    expect(service.calculateCost(tariff, elapsedSeconds)).toBe(expectedRupiah);
  });

  test('applies a cap below the first-hour fee', () => {
    expect(
      service.calculateCost(
        { type: 'hourly', firstHour: 5000, nextHour: 4000, maxPerSession: 0 },
        0,
      ),
    ).toBe(0);
  });

  test('rejects negative and fractional values', () => {
    expect(() => service.calculateCost({ type: 'free' }, -1)).toThrow(
      RangeError,
    );
    expect(() => service.calculateCost({ type: 'free' }, 0.5)).toThrow(
      RangeError,
    );
    expect(() =>
      service.calculateCost({ type: 'flat', flatFee: -1 }, 0),
    ).toThrow(RangeError);
    expect(() =>
      service.calculateCost({ type: 'hourly', firstHour: 1, nextHour: -1 }, 0),
    ).toThrow(RangeError);
    expect(() =>
      service.calculateCost(
        { type: 'hourly', firstHour: 1, nextHour: 1, maxPerSession: -1 },
        0,
      ),
    ).toThrow(RangeError);
  });

  test('the application provides the real calculator', async () => {
    const { app } = await buildTestApp();
    try {
      expect(app.get(TariffService).calculateCost(cases[4].tariff, 3601)).toBe(
        9000,
      );
    } finally {
      await app.close();
    }
  });
});

test('media and tariff services can be overridden without implementing either feature', async () => {
  const calculateCost: CalculateCost = jest.fn().mockReturnValue(9000);
  const photo = Buffer.from('fixture');
  const storage = { read: jest.fn().mockResolvedValue(photo) };
  const { app } = await buildTestApp({
    override: (builder) => {
      builder.overrideProvider(TariffService).useValue({ calculateCost });
      builder.overrideProvider(PhotoStorage).useValue(storage);
    },
  });
  try {
    expect(
      app
        .get(TariffService)
        .calculateCost(cases[4].tariff, cases[4].elapsedSeconds),
    ).toBe(9000);
    expect(calculateCost).toHaveBeenCalledWith(cases[4].tariff, 3601);
    await expect(app.get(PhotoStorage).read('fixture-key')).resolves.toBe(
      photo,
    );
    expect(storage.read).toHaveBeenCalledWith('fixture-key');
  } finally {
    await app.close();
  }
});
