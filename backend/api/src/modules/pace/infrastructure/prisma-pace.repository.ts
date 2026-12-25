import { Injectable } from '@nestjs/common';
import type { CardStatement } from '../../financial-accounts/domain/card-statement';
import { loadCardStatements, userToday } from '../../financial-accounts/infrastructure/card-statements';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import type { LedgerRow, PaceProfile, PaceRepository, PaceSources } from '../domain/pace.repository';

const day = (value: string) => new Date(`${value}T00:00:00.000Z`);
const text = (value: Date) => value.toISOString().slice(0, 10);
const magnitude = (value: bigint) => (value < 0n ? -value : value);

@Injectable()
export class PrismaPaceRepository implements PaceRepository {
  constructor(private readonly prisma: PrismaService) {}

  async profile(userId: string): Promise<PaceProfile | null> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId }, select: { timezone: true, fiscalMonthStartDay: true, defaultCurrencyCode: true },
    });
    if (!user) return null;
    const currency = await this.prisma.currency.findUnique({ where: { code: user.defaultCurrencyCode }, select: { minorDigits: true } });
    return { ...user, minorDigits: currency?.minorDigits ?? 0 };
  }

  async sources(userId: string, currencyCode: string, historyFrom: string, today: string): Promise<PaceSources> {
    const range = { gte: day(historyFrom), lte: day(today) };
    const [expenses, refunds, categories, accounts, sums, rules, loans, plans, paidRules] = await Promise.all([
      this.prisma.transaction.findMany({
        where: { userId, deletedAt: null, type: 'expense', currencyCode, occurredOn: range },
        select: { id: true, clientId: true, amountMinor: true, categoryId: true, occurredOn: true, countsTowardBudget: true, recurringRuleId: true, merchant: true, notes: true },
      }),
      this.prisma.transaction.findMany({
        where: { userId, deletedAt: null, type: 'refund', currencyCode, refundOf: { type: 'expense', deletedAt: null, occurredOn: range } },
        select: { id: true, amountMinor: true, refundOf: { select: { clientId: true, categoryId: true, occurredOn: true, countsTowardBudget: true, recurringRuleId: true } } },
      }),
      this.prisma.category.findMany({ where: { userId }, select: { id: true, name: true, parentId: true } }),
      this.prisma.financialAccount.findMany({
        where: { userId, archivedAt: null, currencyCode },
        select: {
          id: true, type: true, name: true, initialBalanceMinor: true, openedOn: true, paymentDueDay: true,
          statementDueMinor: true, statementCloseDay: true,
        },
      }),
      // Only what happened from the day each account started counts toward its balance.
      this.prisma.$queryRaw<{ accountId: string; total: string; paid: string }[]>(Prisma.sql`
        SELECT t."accountId", COALESCE(SUM(t."amountMinor"), 0)::text AS total,
          COALESCE(SUM(t."amountMinor") FILTER (WHERE t."amountMinor" > 0), 0)::text AS paid
        FROM "Transaction" t JOIN "FinancialAccount" a ON a.id = t."accountId"
        WHERE t."userId" = ${userId}::uuid AND t."deletedAt" IS NULL AND t."occurredOn" >= a."openedOn"
          AND a."archivedAt" IS NULL AND a."currencyCode" = ${currencyCode}
        GROUP BY t."accountId"`),
      this.prisma.recurringRule.findMany({
        where: { userId, active: true, currencyCode, type: { in: ['income', 'expense'] } },
        select: {
          id: true, type: true, mode: true, name: true, amountMinor: true, unit: true, interval: true, startDate: true, endDate: true,
          nextExecutionDate: true, countsTowardBudget: true, account: { select: { type: true } }, category: { select: { name: true } },
        },
      }),
      this.prisma.loan.findMany({
        where: { userId, archivedAt: null, currencyCode },
        select: { name: true, installmentMinor: true, outstandingMinor: true, nextDueDate: true, frequency: true, interestRateBps: true },
      }),
      this.prisma.cardInstallmentPlan.findMany({
        where: { userId, status: 'active', currencyCode },
        select: { accountId: true, totalMinor: true, installmentMinor: true, installmentCount: true, firstDueOn: true },
      }),
      this.prisma.recurringOccurrence.findMany({ where: { rule: { userId } }, select: { transactionClientId: true } }),
    ]);

    const byAccount = new Map(sums.map(row => [row.accountId, row]));
    const balance = (a: (typeof accounts)[number]) => a.initialBalanceMinor + BigInt(byAccount.get(a.id)?.total ?? 0);
    const wallets = accounts.filter(a => a.type !== 'credit');
    const credit = accounts.filter(a => a.type === 'credit');
    const statements = credit.length
      ? await loadCardStatements(this.prisma, userId, credit, await userToday(this.prisma, userId))
      : new Map<string, CardStatement>();
    // A hand-entered expense linked to a bill keeps no rule id of its own.
    const linked = new Set(paidRules.map(row => row.transactionClientId));
    const ledger: LedgerRow[] = [
      ...expenses.map(row => ({
        id: row.id, amountMinor: magnitude(row.amountMinor), categoryId: row.categoryId, date: text(row.occurredOn),
        counts: row.countsTowardBudget, recurring: row.recurringRuleId !== null || linked.has(row.clientId), label: row.merchant ?? row.notes,
      })),
      ...refunds.map(({ id, amountMinor, refundOf }) => ({
        id, amountMinor: -magnitude(amountMinor), categoryId: refundOf!.categoryId, date: text(refundOf!.occurredOn),
        counts: refundOf!.countsTowardBudget, recurring: refundOf!.recurringRuleId !== null || linked.has(refundOf!.clientId), label: null,
      })),
    ];
    return {
      ledger,
      categories,
      walletMinor: wallets.length ? wallets.reduce((sum, a) => sum + balance(a), 0n) : null,
      rules: rules.map(({ account, category, ...rule }) => ({
        ...rule, name: rule.name ?? category?.name ?? null, startDate: text(rule.startDate), endDate: rule.endDate ? text(rule.endDate) : null,
        nextExecutionDate: text(rule.nextExecutionDate), onCreditAccount: account?.type === 'credit',
      })),
      loans: loans.map(loan => ({ ...loan, nextDueDate: loan.nextDueDate ? text(loan.nextDueDate) : null })),
      cards: credit.map(a => {
        const paid = BigInt(byAccount.get(a.id)?.paid ?? 0);
        const statement = a.statementDueMinor === null ? null : a.statementDueMinor > paid ? a.statementDueMinor - paid : 0n;
        const debt = -balance(a);
        return {
          name: a.name, paymentDueDay: a.paymentDueDay, debtMinor: debt > 0n ? debt : 0n, statementRemainingMinor: statement,
          statement: statements.get(a.id) ?? null,
          plans: plans.filter(p => p.accountId === a.id).map(p => ({
            totalMinor: p.totalMinor, installmentMinor: p.installmentMinor, installmentCount: p.installmentCount, firstDueOn: text(p.firstDueOn),
          })),
        };
      }),
    };
  }
}
