/** MOB-P6-015: everything still to pay (and to receive) before the period ends. Pure. */
import { buildSchedule } from '../../card-installments/domain/card-installment';
import type { CardStatement } from '../../financial-accounts/domain/card-statement';
import { schedule, scheduleDueDates, type LoanFrequency } from '../../loans/domain/loan';
import { occurrencesInRange } from '../../recurring/domain/calendar';
import type { PaceDue, PaceInput } from './pace';

export interface RuleRow {
  id: string;
  type: string;
  mode: 'auto' | 'remind';
  name: string | null;
  /** Signed: expense negative. */
  amountMinor: bigint;
  unit: 'day' | 'week' | 'month' | 'year';
  interval: number;
  startDate: string;
  endDate: string | null;
  nextExecutionDate: string;
  onCreditAccount: boolean;
  countsTowardBudget: boolean;
}
export interface LoanRow {
  name: string;
  installmentMinor: bigint | null;
  outstandingMinor: bigint;
  nextDueDate: string | null;
  frequency: LoanFrequency;
  interestRateBps: number;
}
export interface CardRow {
  name: string;
  paymentDueDay: number | null;
  /** What the card owes now, installments not yet due included. */
  debtMinor: bigint;
  statementRemainingMinor: bigint | null;
  /** Known only with both a close and a due day. */
  statement?: CardStatement | null;
  plans: { totalMinor: bigint; installmentMinor: bigint; installmentCount: number; firstDueOn: string }[];
}
export interface DueInput { today: string; to: string; rules: RuleRow[]; loans: LoanRow[]; cards: CardRow[] }

const iso = (year: number, month: number, day: number) => {
  const last = new Date(Date.UTC(year, month + 1, 0)).getUTCDate();
  return new Date(Date.UTC(year, month, Math.min(day, last))).toISOString().slice(0, 10);
};

/** The card's due day on or after `today`, clamped to short months. */
function nextCardDue(today: string, day: number): string {
  const year = Number(today.slice(0, 4));
  const month = Number(today.slice(5, 7)) - 1;
  const here = iso(year, month, day);
  return here >= today ? here : iso(year, month + 1, day);
}

export function buildDues(input: DueInput): { dues: PaceDue[]; incomes: PaceInput['incomes'] } {
  const dues: PaceDue[] = [];
  const incomes: PaceInput['incomes'] = [];
  for (const rule of input.rules) {
    if (rule.type !== 'expense' && rule.type !== 'income') continue;
    // From the next one not yet posted, so an overdue bill stays listed.
    const dates = occurrencesInRange({
      nextExecutionDate: rule.nextExecutionDate, startDate: rule.startDate, endDate: rule.endDate,
      rangeFrom: rule.nextExecutionDate, rangeTo: input.to, unit: rule.unit, interval: rule.interval, active: true,
    });
    for (const date of dates) {
      if (rule.type === 'income') {
        if (!rule.onCreditAccount) incomes.push({ date: date < input.today ? input.today : date, amountMinor: rule.amountMinor });
        continue;
      }
      dues.push({
        date, amountMinor: -rule.amountMinor, kind: rule.mode === 'remind' ? 'bill' : 'recurring', name: rule.name ?? '',
        ruleId: rule.id, counts: rule.countsTowardBudget, cash: !rule.onCreditAccount,
      });
    }
  }
  const owed = (kind: 'loan' | 'card', name: string, date: string, amountMinor: bigint) => {
    if (amountMinor > 0n) dues.push({ date, amountMinor, kind, name, ruleId: null, counts: false, cash: true });
  };
  for (const loan of input.loans) {
    if (!loan.installmentMinor || !loan.nextDueDate) continue;
    const rows = schedule(loan.outstandingMinor, loan.interestRateBps, loan.frequency, loan.installmentMinor);
    // A payment that never covers the interest has no plan: the next one is still owed.
    const payments = rows?.map(row => row.paymentMinor)
      ?? [loan.installmentMinor < loan.outstandingMinor ? loan.installmentMinor : loan.outstandingMinor];
    const dates = scheduleDueDates(loan.nextDueDate, loan.frequency, payments.length);
    for (const [index, date] of dates.entries()) {
      if (date === null || date > input.to) break;
      owed('loan', loan.name, date, payments[index]!);
    }
  }
  for (const card of input.cards) {
    if (card.debtMinor <= 0n || card.paymentDueDay === null) continue;
    const later = (due: string) => card.plans.flatMap(buildSchedule).filter(period => period.dueOn > due)
      .reduce((total, period) => total + period.amountMinor, 0n);
    if (card.statement) {
      const { dueOn, nextDueOn, remainingMinor } = card.statement;
      // Late or due beyond the period: still owed, so listed today.
      owed('card', card.name, dueOn < input.today || dueOn > input.to ? input.today : dueOn, remainingMinor);
      if (nextDueOn <= input.to) owed('card', card.name, nextDueOn, card.debtMinor - remainingMinor - later(nextDueOn));
      continue;
    }
    const due = nextCardDue(input.today, card.paymentDueDay);
    if (due > input.to) {
      owed('card', card.name, input.today, card.statementRemainingMinor ?? 0n);
      continue;
    }
    owed('card', card.name, due, card.debtMinor - later(due));
  }
  dues.sort((a, b) => a.date.localeCompare(b.date));
  return { dues, incomes };
}
