/** MOB-P6-023: what a credit card still asks for from its last closed statement. Pure; days are YYYY-MM-DD. */
import { buildSchedule } from '../../card-installments/domain/card-installment';

export type CardStatement = {
  closedOn: string;
  dueOn: string;
  /** Due day of the statement still open. */
  nextDueOn: string;
  remainingMinor: bigint;
};

/** `day` of the month `offset` months from `from`, clamped to short months. */
function dayOfMonth(from: string, offset: number, day: number): string {
  const year = Number(from.slice(0, 4));
  const month = Number(from.slice(5, 7)) - 1 + offset;
  const last = new Date(Date.UTC(year, month + 1, 0)).getUTCDate();
  return new Date(Date.UTC(year, month, Math.min(day, last))).toISOString().slice(0, 10);
}

const firstAfter = (from: string, day: number) => {
  const here = dayOfMonth(from, 0, day);
  return here > from ? here : dayOfMonth(from, 1, day);
};

export function statementDates(closeDay: number, dueDay: number, today: string) {
  const thisMonth = dayOfMonth(today, 0, closeDay);
  const closedOn = thisMonth <= today ? thisMonth : dayOfMonth(today, -1, closeDay);
  return {
    closedOn,
    dueOn: firstAfter(closedOn, dueDay),
    nextDueOn: firstAfter(firstAfter(closedOn, closeDay), dueDay),
  };
}

export type StatementPlan = {
  purchaseOn: string;
  totalMinor: bigint;
  installmentMinor: bigint;
  installmentCount: number;
  firstDueOn: string;
};

export type StatementInput = {
  openedOn: string;
  closedOn: string;
  dueOn: string;
  initialBalanceMinor: bigint;
  /** Entered when the card was added: closed statements still unpaid then. */
  statementDueMinor: bigint | null;
  /** Signed amounts from `openedOn` on: all, up to `closedOn`, payments after `closedOn`, all payments. */
  sums: { total: bigint; upToClose: bigint; paidAfterClose: bigint; paid: bigint };
  /** Active installment plans of the card. */
  plans: StatementPlan[];
};

const positive = (value: bigint) => (value > 0n ? value : 0n);

export function statementRemaining(input: StatementInput): bigint {
  const { openedOn, closedOn, dueOn, initialBalanceMinor, statementDueMinor, sums, plans } = input;
  let billed: bigint;
  let paid: bigint;
  if (openedOn <= closedOn) {
    // The card debt holds each purchase in full; periods due later are not billed yet.
    const later = plans.filter(plan => plan.purchaseOn <= closedOn)
      .flatMap(buildSchedule)
      .filter(period => period.dueOn > dueOn)
      .reduce((total, period) => total + period.amountMinor, 0n);
    billed = positive(-(initialBalanceMinor + sums.upToClose) - later);
    paid = sums.paidAfterClose;
  } else {
    // Added after the close: the history is not there, only what was entered.
    billed = statementDueMinor ?? 0n;
    paid = sums.paid;
  }
  const left = positive(billed - paid);
  const debt = positive(-(initialBalanceMinor + sums.total));
  return left < debt ? left : debt;
}
