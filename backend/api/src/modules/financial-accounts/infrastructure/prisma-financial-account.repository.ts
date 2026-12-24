import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import type { FinancialAccountRepository } from '../domain/financial-account.repository';
import {
  AccountError, reorderedPositions, sameCreate, updatedFields,
  type AccountOrderItem, type AccountPatch, type AccountQuery, type CreateAccount, type FinancialAccount,
} from '../domain/financial-account';
import type { CardStatement } from '../domain/card-statement';
import { loadCardStatements, userToday } from './card-statements';

const select = {
  id: true, clientId: true, name: true, type: true, currencyCode: true,
  initialBalanceMinor: true, openedOn: true, sortOrder: true, creditLimitMinor: true,
  statementCloseDay: true, paymentDueDay: true, minimumPaymentMinor: true, statementDueMinor: true, archivedAt: true,
  version: true, createdAt: true, updatedAt: true,
} satisfies Prisma.FinancialAccountSelect;
/** What is left of a closed statement after the payments made into the card since it was opened. */
const remaining = (due: bigint | null, paid: bigint): bigint | null =>
  due === null ? null : due > paid ? due - paid : 0n;
type Row = Prisma.FinancialAccountGetPayload<{ select: typeof select }>;

@Injectable()
export class PrismaFinancialAccountRepository implements FinancialAccountRepository {
  constructor(private readonly prisma: PrismaService) {}

  private async snapshot<T>(operation: (tx: Prisma.TransactionClient) => Promise<T>, creating = false): Promise<T> {
    for (let attempt = 0; ; attempt++) {
      try {
        return await this.prisma.$transaction(operation, { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead });
      } catch (error) {
        // Retry a fresh snapshot after concurrent update/create; never swallow business errors.
        if (attempt < 3 && error instanceof Prisma.PrismaClientKnownRequestError &&
          (error.code === 'P2034' ||
            (error.code === 'P2010' && ['40001', '40P01'].includes(String(error.meta?.code))) ||
            (creating && error.code === 'P2002'))) continue;
        throw error;
      }
    }
  }

  private async balances(tx: Prisma.TransactionClient, userId: string, rows: Row[]): Promise<FinancialAccount[]> {
    if (!rows.length) return [];
    // PostgreSQL SUM(bigint) is numeric. Cast to text to preserve sums beyond int64 too. Deleted rows count for the
    // type/currency lock (restoring them must not change denomination) but not for the balance.
    const totals = await tx.$queryRaw<{ accountId: string; total: string; paid: string }[]>(Prisma.sql`
      SELECT t."accountId", COALESCE(SUM(t."amountMinor") FILTER (
        WHERE t."deletedAt" IS NULL AND t."occurredOn" >= a."openedOn"), 0)::text AS total,
        COALESCE(SUM(t."amountMinor") FILTER (
        WHERE t."deletedAt" IS NULL AND t."occurredOn" >= a."openedOn" AND t."amountMinor" > 0), 0)::text AS paid
      FROM "Transaction" t
      JOIN "FinancialAccount" a ON a.id = t."accountId"
      WHERE t."userId" = ${userId}::uuid
        AND t."accountId" IN (${Prisma.join(rows.map(row => Prisma.sql`${row.id}::uuid`))})
      GROUP BY t."accountId"
    `);
    const byId = new Map(totals.map(total => [total.accountId, BigInt(total.total)]));
    const paid = new Map(totals.map(total => [total.accountId, BigInt(total.paid)]));
    const statements = await this.statements(tx, userId, rows);
    return rows.map(row => ({
      ...row, balanceMinor: row.initialBalanceMinor + (byId.get(row.id) ?? 0n), hasTransactions: byId.has(row.id),
      statementRemainingMinor: remaining(row.statementDueMinor, paid.get(row.id) ?? 0n),
      cardStatement: statements.get(row.id) ?? null,
    }));
  }

  private async statements(tx: Prisma.TransactionClient, userId: string, rows: Row[]) {
    const cards = rows.filter(row => row.type === 'credit');
    return cards.length
      ? loadCardStatements(tx, userId, cards, await userToday(tx, userId))
      : new Map<string, CardStatement>();
  }

  private async currency(tx: Prisma.TransactionClient, code: string): Promise<void> {
    if (!await tx.currency.findUnique({ where: { code }, select: { code: true } })) {
      throw new AccountError('VALIDATION_ERROR');
    }
  }

  create(userId: string, input: CreateAccount) {
    return this.snapshot(async tx => {
      const existing = await tx.financialAccount.findUnique({
        where: { userId_clientId: { userId, clientId: input.clientId } }, select,
      });
      if (existing) {
        const [account] = await this.balances(tx, userId, [existing]);
        if (!sameCreate(account, input)) throw new AccountError('ACCOUNT_CONFLICT');
        return { account, created: false };
      }
      await this.currency(tx, input.currencyCode);
      // The wallet starts today in the person's own timezone.
      const owner = await tx.user.findUnique({ where: { id: userId }, select: { timezone: true } });
      const openedOn = new Date(new Intl.DateTimeFormat('en-CA', { timeZone: owner?.timezone ?? 'Asia/Ho_Chi_Minh' }).format(new Date()));
      const row = await tx.financialAccount.create({ data: { ...input, userId, openedOn }, select });
      const [account] = await this.balances(tx, userId, [row]);
      return { account: account!, created: true };
    }, true);
  }

  find(userId: string, id: string) {
    return this.snapshot(async tx => {
      const row = await tx.financialAccount.findFirst({ where: { id, userId }, select });
      if (!row) throw new AccountError('ACCOUNT_NOT_FOUND');
      return (await this.balances(tx, userId, [row]))[0];
    });
  }

  list(userId: string, query: AccountQuery) {
    return this.snapshot(async tx => {
      const where: Prisma.FinancialAccountWhereInput = {
        userId, ...(query.status === 'all' ? {} : { archivedAt: query.status === 'active' ? null : { not: null } }),
      };
      const rows = await tx.financialAccount.findMany({
        where, select, orderBy: [{ sortOrder: 'asc' }, { createdAt: 'asc' }, { id: 'asc' }],
        skip: (query.page - 1) * query.pageSize, take: query.pageSize,
      });
      return { items: await this.balances(tx, userId, rows), total: await tx.financialAccount.count({ where }) };
    });
  }

  update(userId: string, id: string, patch: AccountPatch) {
    return this.snapshot(async tx => {
      // Lock before checking history and version; concurrent account writes retry a new snapshot.
      const locked = await tx.$queryRaw<{ id: string }[]>`
        SELECT id FROM "FinancialAccount" WHERE id = ${id}::uuid AND "userId" = ${userId}::uuid FOR UPDATE
      `;
      if (!locked.length) throw new AccountError('ACCOUNT_NOT_FOUND');
      const row = await tx.financialAccount.findFirstOrThrow({ where: { id, userId }, select });
      // Include deleted transactions: changing their denomination/type would corrupt restored history.
      const hasTransactions = await tx.transaction.count({ where: { accountId: id } }) > 0;
      const fields = updatedFields({ ...row, balanceMinor: row.initialBalanceMinor, hasTransactions, statementRemainingMinor: null, cardStatement: null }, patch, hasTransactions);
      await this.currency(tx, fields.currencyCode);
      const saved = await tx.financialAccount.update({
        where: { id, userId, version: patch.version },
        data: { ...fields, version: { increment: 1 },
          ...(patch.archived === undefined ? {} : { archivedAt: patch.archived ? row.archivedAt ?? new Date() : null }),
        }, select,
      });
      return (await this.balances(tx, userId, [saved]))[0];
    });
  }

  reorder(userId: string, items: AccountOrderItem[]) {
    return this.snapshot(async tx => {
      // Lock every active account in a fixed order so concurrent reorders and edits serialize without deadlock.
      await tx.$queryRaw`
        SELECT id FROM "FinancialAccount" WHERE "userId" = ${userId}::uuid AND "archivedAt" IS NULL ORDER BY id FOR UPDATE
      `;
      const active = await tx.financialAccount.findMany({ where: { userId, archivedAt: null }, select });
      for (const change of reorderedPositions(active, items)) {
        await tx.financialAccount.update({
          where: { id: change.id, userId }, data: { sortOrder: change.sortOrder, version: { increment: 1 } },
        });
      }
      const rows = await tx.financialAccount.findMany({
        where: { userId, archivedAt: null }, select, orderBy: [{ sortOrder: 'asc' }, { createdAt: 'asc' }, { id: 'asc' }],
      });
      return this.balances(tx, userId, rows);
    });
  }
}
