import { statementDates, statementRemaining, type StatementInput } from './card-statement';

describe('MOB-P6-023 the closed card statement', () => {
  it('closes on the latest close day and is due on the first due day after it', () => {
    expect(statementDates(5, 25, '2026-12-24')).toEqual({ closedOn: '2026-12-05', dueOn: '2026-12-25', nextDueOn: '2027-01-25' });
    // The close day itself closes the statement.
    expect(statementDates(5, 25, '2026-12-05').closedOn).toBe('2026-12-05');
    expect(statementDates(5, 25, '2026-12-04').closedOn).toBe('2026-11-05');
    // Due in the month after closing, also when both days are the same.
    expect(statementDates(25, 10, '2026-12-24')).toEqual({ closedOn: '2026-11-25', dueOn: '2026-12-10', nextDueOn: '2027-01-10' });
    expect(statementDates(15, 15, '2026-12-20')).toEqual({ closedOn: '2026-12-15', dueOn: '2027-01-15', nextDueOn: '2027-02-15' });
    // Short months are clamped.
    expect(statementDates(31, 30, '2027-03-01')).toEqual({ closedOn: '2027-02-28', dueOn: '2027-03-30', nextDueOn: '2027-04-30' });
  });

  const input = (patch: Partial<StatementInput> = {}): StatementInput => ({
    openedOn: '2026-10-01', closedOn: '2026-12-05', dueOn: '2026-12-25',
    initialBalanceMinor: -1000n, statementDueMinor: null,
    sums: { total: -500n, upToClose: -200n, paidAfterClose: 0n, paid: 0n },
    plans: [], ...patch,
  });

  it('is the debt at the close, less what was paid since', () => {
    expect(statementRemaining(input())).toBe(1200n);
    expect(statementRemaining(input({ sums: { total: 700n, upToClose: -200n, paidAfterClose: 1200n, paid: 1200n } }))).toBe(0n);
    // Spending after the close waits for the next statement.
    expect(statementRemaining(input({ sums: { total: -900n, upToClose: -200n, paidAfterClose: 400n, paid: 400n } }))).toBe(800n);
  });

  it('leaves installments that are due later out of this statement', () => {
    const plan = { purchaseOn: '2026-11-01', totalMinor: 900n, installmentMinor: 300n, installmentCount: 3, firstDueOn: '2026-12-25' };
    expect(statementRemaining(input({ plans: [plan] }))).toBe(600n);
    // Bought after the close: not in this statement, so nothing to take off.
    expect(statementRemaining(input({ plans: [{ ...plan, purchaseOn: '2026-12-06' }] }))).toBe(1200n);
  });

  it('is the entered statement when the card was added after the close', () => {
    const added = { openedOn: '2026-12-10', statementDueMinor: 700n };
    expect(statementRemaining(input({ ...added, sums: { total: 100n, upToClose: 0n, paidAfterClose: 100n, paid: 100n } }))).toBe(600n);
    expect(statementRemaining(input({ openedOn: '2026-12-10' }))).toBe(0n);
  });

  it('never asks for more than the card owes now', () => {
    expect(statementRemaining(input({ sums: { total: 950n, upToClose: -200n, paidAfterClose: 0n, paid: 0n } }))).toBe(50n);
  });
});
