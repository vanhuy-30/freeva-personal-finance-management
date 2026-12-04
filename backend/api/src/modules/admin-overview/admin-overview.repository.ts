import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';

const DAY_MS = 86_400_000;
/** Staff work in Vietnam (UTC+7, no daylight saving): days on this page are Vietnam days. */
const VN_OFFSET_MS = 7 * 3_600_000;
const RECENT_CONFIG_CHANGES = 3;

/** Midnight of the Vietnam day that contains [at], as a UTC instant. */
export function vnDayStart(at: Date): Date {
  return new Date(Math.floor((at.getTime() + VN_OFFSET_MS) / DAY_MS) * DAY_MS - VN_OFFSET_MS);
}

/** "2026-11-30" for the Vietnam day that starts at [start]. */
function vnDate(start: Date): string {
  return new Date(start.getTime() + VN_OFFSET_MS).toISOString().slice(0, 10);
}

/**
 * WA-P7-E01: Tổng quan. Counts only, straight from the database: no amounts, notes, emails or ids.
 * "Active" = a session used in the last 30 days (sessions are touched at most hourly).
 */
@Injectable()
export class AdminOverviewRepository {
  constructor(private readonly prisma: PrismaService) {}

  async overview(days: number, now = new Date()) {
    const today = vnDayStart(now);
    const yesterday = new Date(today.getTime() - DAY_MS);
    const windowStart = new Date(today.getTime() - (days - 1) * DAY_MS);
    const [totalUsers, newUsers7Days, active, transactionsToday, transactionsYesterday, perDay, configChanges] =
      await this.prisma.$transaction([
        this.prisma.user.count(),
        this.prisma.user.count({ where: { createdAt: { gte: new Date(now.getTime() - 7 * DAY_MS) } } }),
        this.prisma.$queryRaw<{ n: bigint }[]>`
          SELECT COUNT(DISTINCT "userId") AS n FROM "AuthSession"
          WHERE "lastUsedAt" >= ${new Date(now.getTime() - 30 * DAY_MS)}`,
        this.prisma.transaction.count({ where: { deletedAt: null, createdAt: { gte: today } } }),
        this.prisma.transaction.count({ where: { deletedAt: null, createdAt: { gte: yesterday, lt: today } } }),
        this.prisma.$queryRaw<{ day: string; n: bigint }[]>`
          SELECT to_char(("createdAt" AT TIME ZONE 'Asia/Ho_Chi_Minh')::date, 'YYYY-MM-DD') AS day, COUNT(*) AS n
          FROM "User" WHERE "createdAt" >= ${windowStart}
          GROUP BY 1`,
        this.prisma.appConfigChange.findMany({
          orderBy: [{ occurredAt: 'desc' }, { id: 'desc' }],
          take: RECENT_CONFIG_CHANGES,
          select: { kind: true, key: true, before: true, after: true, occurredAt: true },
        }),
      ]);
    const counts = new Map(perDay.map((row) => [row.day, Number(row.n)]));
    const newUsersPerDay = Array.from({ length: days }, (_, i) => {
      const date = vnDate(new Date(windowStart.getTime() + i * DAY_MS));
      return { date, count: counts.get(date) ?? 0 };
    });
    return {
      generatedAt: now.toISOString(),
      users: { total: totalUsers, newLast7Days: newUsers7Days, activeLast30Days: Number(active[0]?.n ?? 0) },
      transactions: { today: transactionsToday, yesterday: transactionsYesterday },
      newUsersPerDay,
      recentConfigChanges: configChanges.map((change) => ({ ...change, occurredAt: change.occurredAt.toISOString() })),
    };
  }
}
