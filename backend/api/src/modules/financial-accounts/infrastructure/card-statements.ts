import { Prisma } from '@prisma/client';
import { statementDates, statementRemaining, type CardStatement } from '../domain/card-statement';

export type StatementCard = {
  id: string;
  initialBalanceMinor: bigint;
  openedOn: Date;
  statementDueMinor: bigint | null;
  statementCloseDay: number | null;
  paymentDueDay: number | null;
};

const text = (date: Date) => date.toISOString().slice(0, 10);

/** Today in the person's own timezone. */
export async function userToday(db: Prisma.TransactionClient, userId: string): Promise<string> {
  const owner = await db.user.findUnique({ where: { id: userId }, select: { timezone: true } });
  return new Intl.DateTimeFormat('en-CA', { timeZone: owner?.timezone ?? 'Asia/Ho_Chi_Minh' }).format(new Date());
}

/** The closed statement of each card that has both a close and a due day, keyed by account id. */
export async function loadCardStatements(
  db: Prisma.TransactionClient,
  userId: string,
  accounts: StatementCard[],
  today: string,
): Promise<Map<string, CardStatement>> {
  const cards = accounts.flatMap(card => card.statementCloseDay !== null && card.paymentDueDay !== null
    ? [{ card, ...statementDates(card.statementCloseDay, card.paymentDueDay, today) }]
    : []);
  const result = new Map<string, CardStatement>();
  if (!cards.length) return result;
  const plans = await db.cardInstallmentPlan.findMany({
    where: { userId, status: 'active', accountId: { in: cards.map(({ card }) => card.id) }, transaction: { deletedAt: null } },
    select: {
      accountId: true, totalMinor: true, installmentMinor: true, installmentCount: true, firstDueOn: true,
      transaction: { select: { occurredOn: true } },
    },
  });
  for (const { card, closedOn, dueOn, nextDueOn } of cards) {
    const [sums] = await db.$queryRaw<{ total: string; upToClose: string; paidAfterClose: string; paid: string }[]>(Prisma.sql`
      SELECT COALESCE(SUM("amountMinor"), 0)::text AS total,
        COALESCE(SUM("amountMinor") FILTER (WHERE "occurredOn" <= ${closedOn}::date), 0)::text AS "upToClose",
        COALESCE(SUM("amountMinor") FILTER (WHERE "amountMinor" > 0 AND "occurredOn" > ${closedOn}::date), 0)::text AS "paidAfterClose",
        COALESCE(SUM("amountMinor") FILTER (WHERE "amountMinor" > 0), 0)::text AS paid
      FROM "Transaction"
      WHERE "userId" = ${userId}::uuid AND "accountId" = ${card.id}::uuid AND "deletedAt" IS NULL
        AND "occurredOn" >= ${text(card.openedOn)}::date`);
    result.set(card.id, {
      closedOn,
      dueOn,
      nextDueOn,
      remainingMinor: statementRemaining({
        openedOn: text(card.openedOn),
        closedOn,
        dueOn,
        initialBalanceMinor: card.initialBalanceMinor,
        statementDueMinor: card.statementDueMinor,
        sums: {
          total: BigInt(sums!.total), upToClose: BigInt(sums!.upToClose),
          paidAfterClose: BigInt(sums!.paidAfterClose), paid: BigInt(sums!.paid),
        },
        plans: plans.filter(plan => plan.accountId === card.id).map(plan => ({
          purchaseOn: text(plan.transaction.occurredOn), totalMinor: plan.totalMinor,
          installmentMinor: plan.installmentMinor, installmentCount: plan.installmentCount, firstDueOn: text(plan.firstDueOn),
        })),
      }),
    });
  }
  return result;
}
