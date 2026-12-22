/** MOB-P6-015: everything still to pay (and to receive) before the period ends. Pure. */
import { buildSchedule } from '../../card-installments/domain/card-installment';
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
export interface LoanRow { name: string; installmentMinor: bigint | null; outstandingMinor: bigint; nextDueDate: string | null }
export interface CardRow {
  name: string;
  paymentDueDay: number | null;
  /** What the card owes now, installments not yet due included. */
  debtMinor: bigint;
  statementRemainingMinor: bigint | null;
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
    if (!loan.installmentMinor || !loan.nextDueDate || loan.nextDueDate > input.to) continue;
    owed('loan', loan.name, loan.nextDueDate, loan.installmentMinor < loan.outstandingMinor ? loan.installmentMinor : loan.outstandingMinor);
  }
  for (const card of input.cards) {
    if (card.debtMinor <= 0n || card.paymentDueDay === null) continue;
    const due = nextCardDue(input.today, card.paymentDueDay);
    if (due > input.to) {
      owed('card', card.name, input.today, card.statementRemainingMinor ?? 0n);
      continue;
    }
    const later = card.plans.flatMap(buildSchedule).filter(period => period.dueOn > due)
      .reduce((total, period) => total + period.amountMinor, 0n);
    owed('card', card.name, due, card.debtMinor - later);
  }
  dues.sort((a, b) => a.date.localeCompare(b.date));
  return { dues, incomes };
}
