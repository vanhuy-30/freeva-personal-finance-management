import { buildDues, type CardRow, type DueInput, type RuleRow } from './dues';

const rule = (patch: Partial<RuleRow> = {}): RuleRow => ({
  id: 'r', type: 'expense', mode: 'remind', name: 'Điện', amountMinor: -100n, unit: 'month', interval: 1,
  startDate: '2026-11-05', endDate: null, nextExecutionDate: '2026-11-15', onCreditAccount: false, countsTowardBudget: true, ...patch,
});
const card = (patch: Partial<CardRow> = {}): CardRow => ({
  name: 'Thẻ chính', paymentDueDay: 25, debtMinor: 10_400n, statementRemainingMinor: null, plans: [], ...patch,
});
const plan = (firstDueOn: string) => ({ totalMinor: 3000n, installmentMinor: 500n, installmentCount: 6, firstDueOn });
const input = (patch: Partial<DueInput> = {}): DueInput => ({ today: '2026-11-10', to: '2026-11-30', rules: [], loans: [], cards: [], ...patch });

describe('buildDues', () => {
  it('keeps an overdue bill with its date and lists every weekly occurrence', () => {
    const { dues } = buildDues(input({ rules: [rule({ nextExecutionDate: '2026-11-01', unit: 'week' })] }));
    expect(dues.map(d => d.date)).toEqual(['2026-11-01', '2026-11-08', '2026-11-15', '2026-11-22', '2026-11-29']);
    expect(dues[0]).toMatchObject({ amountMinor: 100n, kind: 'bill', cash: true, counts: true });
  });

  it('counts a recurring card expense in the forecast but not as cash', () => {
    const { dues } = buildDues(input({ rules: [rule({ mode: 'auto', onCreditAccount: true })] }));
    expect(dues).toMatchObject([{ kind: 'recurring', cash: false, counts: true }]);
  });

  it('lists income apart and leaves transfers out', () => {
    const result = buildDues(input({ rules: [
      rule({ mode: 'auto', type: 'income', amountMinor: 900n }), rule({ mode: 'auto', type: 'transfer' }),
    ] }));
    expect(result).toEqual({ dues: [], incomes: [{ date: '2026-11-15', amountMinor: 900n }] });
  });

  it('takes every weekly instalment left in the period, an overdue month included', () => {
    const loan = { name: 'Vay', installmentMinor: 1000n, outstandingMinor: 3500n, nextDueDate: '2026-11-03', frequency: 'weekly' as const, interestRateBps: 0 };
    expect(buildDues(input({ loans: [loan] })).dues.map(due => [due.date, due.amountMinor]))
      .toEqual([['2026-11-03', 1000n], ['2026-11-10', 1000n], ['2026-11-17', 1000n], ['2026-11-24', 500n]]);
    const late = { ...loan, frequency: 'monthly' as const, nextDueDate: '2026-10-25' };
    expect(buildDues(input({ loans: [late] })).dues.map(due => due.date)).toEqual(['2026-10-25', '2026-11-25']);
  });

  it('takes the loan instalment due by the end of the period, never more than what is left', () => {
    const loan = { name: 'Vay', installmentMinor: 6500n, outstandingMinor: 5000n, nextDueDate: '2026-11-25', frequency: 'monthly' as const, interestRateBps: 0 };
    expect(buildDues(input({ loans: [loan, { ...loan, nextDueDate: '2026-12-25' }] })).dues)
      .toEqual([{ date: '2026-11-25', amountMinor: 5000n, kind: 'loan', name: 'Vay', ruleId: null, counts: false, cash: true }]);
  });

  it('asks the card only for this period: later instalments stay out, this one is inside the debt', () => {
    // Periods of 500 from 25/11: four are after the November due day, so 10 400 - 2 000.
    const { dues } = buildDues(input({ cards: [card({ plans: [{ ...plan('2026-10-25'), installmentCount: 6 }] })] }));
    expect(dues).toMatchObject([{ date: '2026-11-25', amountMinor: 8400n, kind: 'card', counts: false, cash: true }]);
  });

  it('after the due day only an unpaid statement is still owed, today', () => {
    expect(buildDues(input({ cards: [card({ paymentDueDay: 5 })] })).dues).toEqual([]);
    expect(buildDues(input({ cards: [card({ paymentDueDay: 5, statementRemainingMinor: 700n })] })).dues)
      .toMatchObject([{ date: '2026-11-10', amountMinor: 700n }]);
    expect(buildDues(input({ cards: [card({ debtMinor: 0n })] })).dues).toEqual([]);
  });

  it('clamps day 31 to the end of a 30-day month inside a period starting on the 25th', () => {
    const { dues } = buildDues(input({ today: '2026-11-26', to: '2026-12-24', cards: [card({ paymentDueDay: 31 })] }));
    expect(dues).toMatchObject([{ date: '2026-11-30' }]);
  });
});

describe('MOB-P6-023 buildDues with a closed statement', () => {
  const statement = (patch: Partial<NonNullable<CardRow['statement']>> = {}) =>
    ({ closedOn: '2026-12-05', dueOn: '2026-12-25', nextDueOn: '2027-01-25', remainingMinor: 0n, ...patch });
  const dues = (patch: Partial<CardRow>, today = '2026-12-24', to = '2026-12-31') =>
    buildDues(input({ today, to, cards: [card(patch)] })).dues.map(d => [d.date, d.amountMinor]);

  it('owes nothing the day before the due date once the statement is paid', () => {
    expect(dues({ statement: statement() })).toEqual([]);
  });

  it('owes what is left of the statement on its due date, or today once it is late', () => {
    expect(dues({ statement: statement({ remainingMinor: 700n }) })).toEqual([['2026-12-25', 700n]]);
    expect(dues({ statement: statement({ remainingMinor: 700n }) }, '2026-12-28')).toEqual([['2026-12-28', 700n]]);
  });

  it('adds the next statement when it falls due inside the period', () => {
    expect(dues({ statement: statement({ remainingMinor: 700n }) }, '2026-12-24', '2027-01-31'))
      .toEqual([['2026-12-25', 700n], ['2027-01-25', 9700n]]);
  });
});
