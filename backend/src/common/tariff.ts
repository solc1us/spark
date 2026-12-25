/** Whole, nonnegative rupiah. Hourly caps are omitted when absent. */
export type Tariff =
  | { type: 'free' }
  | { type: 'flat'; flatFee: number }
  | {
      type: 'hourly';
      firstHour: number;
      nextHour: number;
      maxPerSession?: number;
    };

/** Elapsed time is nonnegative whole seconds, truncated before billing. */
export type CalculateCost = (tariff: Tariff, elapsedSeconds: number) => number;
