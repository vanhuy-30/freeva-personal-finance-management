/**
 * MOB-P6-015: the one place that works out the spending pace label, the month's spending forecast, the
 * money left per day and the end-of-month balance. Pure; screens only show the result.
 */

export type PaceLabel = 'short' | 'over' | 'likely_over' | 'fast' | 'on_track';

export interface PaceSpend {
  date: string;
  /** Positive for spending, negative for a refund. */
  amountMinor: bigint;
  rootCategoryId: string | null;
  counts: boolean;
  /** Posted by a bill or recurring rule. */
  recurring: boolean;
  unusual: boolean;
}

export interface PaceDue {
  date: string;
  amountMinor: bigint;
  kind: 'bill' | 'recurring' | 'card' | 'loan';
  name: string;
  ruleId: string | null;
  /** Part of the spending forecast. */
  counts: boolean;
  /** Leaves a wallet, so part of "upcoming" and the balance. */
  cash: boolean;
}

export interface PaceInput {
  today: string;
  from: string;
  to: string;
  limitMinor: bigint | null;
  /** Null without a wallet: nothing about cash is said then. */
  walletMinor: bigint | null;
  spends: PaceSpend[];
  dues: PaceDue[];
  /** Recurring income not yet received. */
  incomes: { date: string; amountMinor: bigint }[];
  fastPercent: number;
  overPercent: number;
  /** The balance range is rounded to this; 1 keeps it exact. */
  roundTo: bigint;
  /** False when the user switched suggestions off: day-to-day spending is not projected, only known amounts count. */
  forecast: boolean;
}

/** The worst day of the month for the wallet, day-to-day spending included; the parts are up to that day. */
export interface ExpectedShortfall {
  on: string;
  amountMinor: bigint;
  duesMinor: bigint;
  incomeMinor: bigint;
  dailyMinor: bigint;
  days: number;
}

export interface Pace {
  label: PaceLabel | null;
  daysLeft: number;
  limitMinor: bigint | null;
  spentMinor: bigint;
  remainingMinor: bigint | null;
  forecastMinor: bigint;
  usedBps: number | null;
  forecastBps: number | null;
  overPercent: number | null;
  topCategoryId: string | null;
  dailyRegularMinor: bigint;
  upcomingMinor: bigint;
  upcomingCountedMinor: bigint;
  perDayMinor: bigint | null;
  /** What is due beyond the wallet money, day-to-day spending left out; for older apps. */
  shortfallMinor: bigint | null;
  /** Set whenever the label is `short`. */
  expectedShortfall: ExpectedShortfall | null;
  endMinor: bigint | null;
  endLowMinor: bigint | null;
  endHighMinor: bigint | null;
  runsOutOn: string | null;
}

const EARLY_DAYS = 7;
const EARLY_USED_PERCENT = 80n;
const HOLD_DAYS = 2;
const SPREAD_PERCENT = 25n;

const DAY = 86_400_000;
const time = (date: string) => Date.parse(`${date}T00:00:00Z`);
const between = (from: string, to: string) => Math.round((time(to) - time(from)) / DAY);
const addDays = (date: string, n: number) => new Date(time(date) + n * DAY).toISOString().slice(0, 10);
const sum = (rows: { amountMinor: bigint }[]) => rows.reduce((total, row) => total + row.amountMinor, 0n);
const positive = (value: bigint) => (value > 0n ? value : 0n);
const min = (a: bigint, b: bigint) => (a < b ? a : b);
const bps = (value: bigint, limit: bigint) => Number((value * 10000n) / limit);

function roundTo(value: bigint, step: bigint): bigint {
  if (step <= 1n) return value;
  const half = value < 0n ? -(step / 2n) : step / 2n;
  return ((value + half) / step) * step;
}

/** Spending and forecast as they stood at the end of `date`. */
function figures(input: PaceInput, date: string) {
  const seen = input.spends.filter(row => row.counts && row.date >= input.from && row.date <= date);
  const spent = sum(seen);
  const elapsed = between(input.from, date) + 1;
  const regular = input.forecast ? positive(sum(seen.filter(row => !row.recurring && !row.unusual))) / BigInt(elapsed) : 0n;
  // Bills paid after `date` were still ahead on that day.
  const paidLater = input.spends.filter(row => row.counts && row.recurring && row.date > date && row.date <= input.today);
  const counted = sum(input.dues.filter(due => due.counts)) + sum(paidLater);
  const forecast = positive(spent + regular * BigInt(between(date, input.to)) + counted);
  return { spent, regular, forecast };
}

function band(input: PaceInput, forecast: bigint, limit: bigint): PaceLabel {
  if (forecast * 100n > limit * BigInt(input.overPercent)) return 'likely_over';
  return forecast * 100n > limit * BigInt(input.fastPercent) ? 'fast' : 'on_track';
}

/** The forecast band, changed only after a new one held for HOLD_DAYS days; replayed, not stored. */
function heldBand(input: PaceInput, limit: bigint): PaceLabel {
  let date = addDays(input.from, EARLY_DAYS);
  let shown = band(input, figures(input, date).forecast, limit);
  let next: PaceLabel | null = null;
  let held = 0;
  while (date < input.today) {
    date = addDays(date, 1);
    const raw = band(input, figures(input, date).forecast, limit);
    held = raw === shown ? 0 : raw === next ? held + 1 : 1;
    next = raw;
    if (held >= HOLD_DAYS) { shown = raw; held = 0; }
  }
  return shown;
}

/** Wallet money walked day by day; `paceMinor` is day-to-day spending taken from tomorrow on. */
function walk(input: PaceInput, wallet: bigint, paceMinor: bigint) {
  const flow = new Map<string, bigint>();
  const add = (date: string, amount: bigint) => {
    const on = date < input.today ? input.today : date;
    if (on <= input.to) flow.set(on, (flow.get(on) ?? 0n) + amount);
  };
  for (const due of input.dues) if (due.cash) add(due.date, -due.amountMinor);
  for (const income of input.incomes) if (income.date >= input.today) add(income.date, income.amountMinor);
  let running = wallet;
  let lowest = wallet;
  let lowestOn = input.today;
  let runsOutOn: string | null = null;
  for (let date = input.today; date <= input.to; date = addDays(date, 1)) {
    running += (flow.get(date) ?? 0n) - (date === input.today ? 0n : paceMinor);
    if (running < lowest) { lowest = running; lowestOn = date; }
    if (runsOutOn === null && running < 0n) runsOutOn = date;
  }
  return { end: running, lowest, lowestOn, runsOutOn };
}

function expectedShortfall(input: PaceInput, balance: ReturnType<typeof walk>, regular: bigint): ExpectedShortfall {
  const on = balance.lowestOn;
  const days = between(input.today, on);
  return {
    on,
    amountMinor: -balance.lowest,
    duesMinor: sum(input.dues.filter(due => due.cash && due.date <= on)),
    incomeMinor: sum(input.incomes.filter(income => income.date >= input.today && income.date <= on)),
    dailyMinor: regular * BigInt(days),
    days,
  };
}

export function pace(input: PaceInput): Pace {
  const limit = input.limitMinor !== null && input.limitMinor > 0n ? input.limitMinor : null;
  const daysLeft = Math.max(0, between(input.today, input.to));
  const { spent, regular, forecast } = figures(input, input.today);
  const upcoming = sum(input.dues.filter(due => due.cash));
  const upcomingCounted = sum(input.dues.filter(due => due.counts));
  const cash = input.walletMinor === null ? null : walk(input, input.walletMinor, 0n);
  const balance = input.walletMinor === null ? null : walk(input, input.walletMinor, regular);
  const early = between(input.from, input.today) < EARLY_DAYS;
  const duesShort = cash !== null && cash.lowest < 0n;
  // A few days are too few for a daily average: until then only what is due counts.
  const short = duesShort || (!early && balance !== null && balance.lowest < 0n);
  const remaining = limit === null ? null : limit - spent;

  let label: PaceLabel | null = null;
  if (short) label = 'short';
  else if (limit !== null) {
    if (spent > limit) label = 'over';
    else if (!input.forecast) label = null;
    else if (early) label = spent * 100n >= limit * EARLY_USED_PERCENT ? 'fast' : null;
    else label = heldBand(input, limit);
  }

  const bounds = [
    ...(remaining === null ? [] : [remaining - upcomingCounted]),
    ...(cash === null ? [] : [cash.lowest]),
  ];
  const perDay = bounds.length ? positive(bounds.reduce(min)) / BigInt(Math.max(1, daysLeft)) : null;

  const spread = (regular * BigInt(daysLeft) * SPREAD_PERCENT) / 100n;

  const byRoot = new Map<string, bigint>();
  for (const row of input.spends) {
    if (!row.counts || row.recurring || row.unusual || !row.rootCategoryId || row.date < input.from || row.date > input.today) continue;
    byRoot.set(row.rootCategoryId, (byRoot.get(row.rootCategoryId) ?? 0n) + row.amountMinor);
  }
  const top = [...byRoot].sort((a, b) => (b[1] > a[1] ? 1 : b[1] < a[1] ? -1 : 0))[0];

  return {
    label,
    daysLeft,
    limitMinor: limit,
    spentMinor: spent,
    remainingMinor: remaining,
    forecastMinor: forecast,
    usedBps: limit === null ? null : bps(positive(spent), limit),
    forecastBps: limit === null || !input.forecast ? null : bps(forecast, limit),
    overPercent: input.forecast && limit !== null && forecast > limit ? Number(((forecast - limit) * 100n + limit / 2n) / limit) : null,
    topCategoryId: input.forecast ? top?.[0] ?? null : null,
    dailyRegularMinor: regular,
    upcomingMinor: upcoming,
    upcomingCountedMinor: upcomingCounted,
    perDayMinor: perDay,
    shortfallMinor: duesShort ? -cash.lowest : null,
    expectedShortfall: short && balance ? expectedShortfall(input, balance, regular) : null,
    endMinor: balance?.end ?? null,
    endLowMinor: balance && input.forecast ? roundTo(balance.end - spread, input.roundTo) : null,
    endHighMinor: balance && input.forecast ? roundTo(balance.end + spread, input.roundTo) : null,
    runsOutOn: balance?.runsOutOn ?? null,
  };
}
