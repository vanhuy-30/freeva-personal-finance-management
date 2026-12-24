import { pace, type PaceDue, type PaceInput, type PaceSpend } from './pace';

const M = 1_000_000n;
const day = (month: number, d: number) => `2026-${String(month).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
const spend = (date: string, amountMinor: bigint, extra: Partial<PaceSpend> = {}): PaceSpend =>
  ({ date, amountMinor, rootCategoryId: 'food', counts: true, recurring: false, unusual: false, ...extra });
const due = (date: string, amountMinor: bigint, extra: Partial<PaceDue> = {}): PaceDue =>
  ({ date, amountMinor, kind: 'bill', name: 'x', ruleId: null, counts: false, cash: true, ...extra });
/** `regular` every day up to `today`, plus one recurring expense on day 1. */
const month = (m: number, today: number, regular: bigint, fixed: bigint): PaceSpend[] => [
  ...(fixed > 0n ? [spend(day(m, 1), fixed, { recurring: true, rootCategoryId: 'home' })] : []),
  ...Array.from({ length: today }, (_, i) => spend(day(m, i + 1), regular)),
];
const input = (patch: Partial<PaceInput> = {}): PaceInput => ({
  today: day(11, 10), from: day(11, 1), to: day(11, 30), limitMinor: 21n * M, walletMinor: 48_250_000n,
  spends: month(11, 10, 330_000n, 8_100_000n), dues: [], incomes: [], fastPercent: 100, overPercent: 115, roundTo: 100_000n, forecast: true,
  ...patch,
});
const tuition = (counts: boolean) => due(day(11, 15), 6_230_000n, { counts });
const debts = [due(day(11, 25), 10_400_000n, { kind: 'card' }), due(day(11, 25), 6_500_000n, { kind: 'loan' })];

describe('pace (spec data set)', () => {
  it('A: on track, with every derived number', () => {
    expect(pace(input({ dues: [tuition(false), ...debts] }))).toMatchObject({
      label: 'on_track', daysLeft: 20, spentMinor: 11_400_000n, remainingMinor: 9_600_000n, forecastMinor: 18_000_000n,
      upcomingMinor: 23_130_000n, upcomingCountedMinor: 0n, perDayMinor: 480_000n, shortfallMinor: null,
      endMinor: 18_520_000n, endLowMinor: 16_900_000n, endHighMinor: 20_200_000n, overPercent: null,
    });
  });

  it('B: counting the tuition makes it likely over, the end balance stays', () => {
    expect(pace(input({ dues: [tuition(true), ...debts] }))).toMatchObject({
      label: 'likely_over', forecastMinor: 24_230_000n, forecastBps: 11538, overPercent: 15, topCategoryId: 'food',
      perDayMinor: 168_500n, endMinor: 18_520_000n,
    });
  });

  it('C: a bit fast', () => {
    expect(pace(input({
      today: day(10, 21), from: day(10, 1), to: day(10, 31), limitMinor: 16_500_000n, spends: month(10, 21, 280_000n, 8_520_000n),
    }))).toMatchObject({ label: 'fast', usedBps: 8727, forecastMinor: 17_200_000n, perDayMinor: 210_000n });
  });

  it('D: short of money for what is due', () => {
    expect(pace(input({
      walletMinor: 2n * M, dues: [due(day(11, 25), 500_000n, { kind: 'card' }), due(day(11, 25), 2_700_000n, { kind: 'loan' })],
    }))).toMatchObject({
      label: 'short', perDayMinor: 0n, shortfallMinor: 1_200_000n, runsOutOn: day(11, 17), endMinor: -7_800_000n,
    });
  });

  it('E: an excluded one-off leaves the forecast on track', () => {
    const spends = [...month(11, 21, 330_000n, 9_800_000n), spend(day(11, 15), 6_230_000n, { counts: false, recurring: true })];
    expect(pace(input({ today: day(11, 21), spends }))).toMatchObject({
      label: 'on_track', spentMinor: 16_730_000n, usedBps: 7966, forecastMinor: 19_700_000n,
    });
  });

  it('G: no label in the first 7 days unless 80% is used', () => {
    const at = (used: bigint) => pace(input({ today: day(11, 5), limitMinor: 100n, spends: [spend(day(11, 1), used, { recurring: true })] }));
    expect(at(40n).label).toBeNull();
    expect(at(80n).label).toBe('fast');
  });

  it.each([[500_000n, 'on_track'], [650_000n, 'fast'], [650_100n, 'likely_over']])('H: bill %s over 500k spent is %s', (bill, label) => {
    expect(pace(input({
      limitMinor: M, spends: [spend(day(11, 1), 500_000n, { recurring: true })], dues: [due(day(11, 20), bill, { counts: true })],
    })).label).toBe(label);
  });

  it('I: a new result must hold two days before the label changes', () => {
    const spends = [spend(day(11, 1), 500_000n, { recurring: true }), spend(day(11, 10), 200_000n)];
    expect(pace(input({ limitMinor: M, spends })).label).toBe('on_track');
    expect(pace(input({ limitMinor: M, spends, today: day(11, 11) })).label).toBe('fast');
  });

  it('a bill paid today was still ahead on the earlier days', () => {
    const spends = [
      spend(day(11, 1), 200_000n, { recurring: true }), spend(day(11, 1), 100_000n),
      spend(day(11, 10), 500_000n, { recurring: true }), spend(day(11, 10), 10_000n),
    ];
    // Days 8 and 9 had the 500k unpaid, so they were already "fast"; forgetting it would hold "on track".
    expect(pace(input({ limitMinor: M, spends })).label).toBe('fast');
  });
});

describe('pace edges', () => {
  it('over the limit wins over the forecast', () => {
    expect(pace(input({ limitMinor: 10n * M }))).toMatchObject({ label: 'over', perDayMinor: 0n });
  });

  it('salary arriving before the due date is not short', () => {
    const result = pace(input({
      today: day(11, 3), walletMinor: 2n * M, spends: [], incomes: [{ date: day(11, 5), amountMinor: 20n * M }],
      dues: [due(day(11, 25), 10n * M, { kind: 'card' })],
    }));
    expect(result).toMatchObject({ label: null, shortfallMinor: null, perDayMinor: 74_074n });
  });

  it('the expected shortfall adds day-to-day spending and its parts add up', () => {
    const card = due(day(11, 25), 500_000n, { kind: 'card' });
    const loan = due(day(11, 25), 2_700_000n, { kind: 'loan' });
    expect(pace(input({ walletMinor: 2n * M, dues: [card, loan] })).expectedShortfall).toEqual({
      on: day(11, 30), amountMinor: 7_800_000n, duesMinor: 3_200_000n, incomeMinor: 0n, dailyMinor: 6_600_000n, days: 20,
    });
  });

  it('the expected shortfall is taken on the worst day, before a later salary', () => {
    const result = pace(input({
      walletMinor: 2n * M, incomes: [{ date: day(11, 12), amountMinor: M }, { date: day(11, 28), amountMinor: 20n * M }],
      dues: [due(day(11, 9), 200_000n), due(day(11, 25), 6n * M, { kind: 'loan' }), due(day(11, 29), 100_000n)],
    }));
    // 2.0 + 1.0 - 0.2 (overdue) - 6.0 - 17 days of 330k, the evening before the salary.
    expect(result.expectedShortfall).toEqual({
      on: day(11, 27), amountMinor: 8_810_000n, duesMinor: 6_200_000n, incomeMinor: M, dailyMinor: 5_610_000n, days: 17,
    });
  });

  it('day-to-day spending alone can make it short', () => {
    const result = pace(input({ walletMinor: 2n * M }));
    expect(result).toMatchObject({ label: 'short', shortfallMinor: null, runsOutOn: day(11, 17), perDayMinor: 100_000n });
    expect(result.expectedShortfall).toEqual({
      on: day(11, 30), amountMinor: 4_600_000n, duesMinor: 0n, incomeMinor: 0n, dailyMinor: 6_600_000n, days: 20,
    });
  });

  it('the first 7 days look at what is due only', () => {
    const early = { today: day(11, 5), walletMinor: 2n * M, spends: month(11, 5, 330_000n, 0n) };
    expect(pace(input(early))).toMatchObject({ label: null, expectedShortfall: null });
    expect(pace(input({ ...early, dues: debts }))).toMatchObject({ label: 'short', shortfallMinor: 14_900_000n });
  });

  it('no expected shortfall when the money lasts, or without a wallet', () => {
    expect(pace(input()).expectedShortfall).toBeNull();
    expect(pace(input({ walletMinor: null, dues: debts })).expectedShortfall).toBeNull();
  });

  it('no wallet: never short, per day from the budget alone, no end balance', () => {
    expect(pace(input({ walletMinor: null, dues: debts }))).toMatchObject({ label: 'on_track', perDayMinor: 480_000n, endMinor: null, runsOutOn: null });
  });

  it('no budget: only short can show; per day comes from cash', () => {
    expect(pace(input({ limitMinor: null, dues: debts }))).toMatchObject({ label: null, usedBps: null, remainingMinor: null, perDayMinor: 1_567_500n });
  });

  it('last day divides by one; refunds above spending never go negative', () => {
    expect(pace(input({ today: day(11, 30), spends: [] }))).toMatchObject({ daysLeft: 0, perDayMinor: 21n * M });
    expect(pace(input({ spends: [spend(day(11, 2), -100n)] }))).toMatchObject({ usedBps: 0, forecastMinor: 0n, dailyRegularMinor: 0n });
  });
});

describe('pace with forecasts switched off', () => {
  const off = (patch: Partial<PaceInput> = {}) => pace(input({ forecast: false, ...patch }));

  it('keeps what is known and says nothing about the rest of the month', () => {
    expect(off({ dues: [tuition(true), ...debts] })).toMatchObject({
      label: null, spentMinor: 11_400_000n, remainingMinor: 9_600_000n, usedBps: 5428, upcomingMinor: 23_130_000n, perDayMinor: 168_500n,
      forecastMinor: 17_630_000n, forecastBps: null, overPercent: null, topCategoryId: null, dailyRegularMinor: 0n, expectedShortfall: null,
      endMinor: 25_120_000n, endLowMinor: null, endHighMinor: null,
    });
  });

  it('still says a budget already passed is over', () => {
    expect(off({ limitMinor: 11n * M })).toMatchObject({ label: 'over', overPercent: null });
  });

  it('is short only when what is due does not fit, never because of day-to-day spending', () => {
    expect(off({ walletMinor: 2n * M })).toMatchObject({ label: null, expectedShortfall: null });
    expect(off({ walletMinor: 2n * M, dues: [due(day(11, 25), 3_200_000n, { kind: 'card' })] })).toMatchObject({
      label: 'short', runsOutOn: day(11, 25), expectedShortfall: { amountMinor: 1_200_000n, dailyMinor: 0n },
    });
  });
});
