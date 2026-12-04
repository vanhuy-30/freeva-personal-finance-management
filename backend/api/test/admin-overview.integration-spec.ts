import { randomBytes, randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { configureHttp } from '../src/core/http/configure-http';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { AdminOverviewModule } from '../src/modules/admin-overview/admin-overview.module';
import { vnDayStart } from '../src/modules/admin-overview/admin-overview.repository';
import { removeStaff, seedStaffSession } from './support/staff-session';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

type Overview = {
  users: { total: number; newLast7Days: number; activeLast30Days: number };
  transactions: { today: number; yesterday: number };
  newUsersPerDay: { date: string; count: number }[];
  recentConfigChanges: { kind: string; key: string; before: unknown; after: unknown; occurredAt: string }[];
};

const DAY = 86_400_000;

describe('WA-P7-E01 admin Tổng quan (HTTP + PostgreSQL)', () => {
  const staffToken = randomBytes(32).toString('hex');
  const staffActorId = randomUUID();
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;
  const userIds: string[] = [];
  const changeIds: string[] = [];

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          NODE_ENV: 'test',
        })] }),
        PrismaModule, AdminOverviewModule,
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    configureHttp(app);
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    await seedStaffSession(prisma, staffActorId, staffToken);
  });

  afterAll(async () => {
    await prisma.transaction.deleteMany({ where: { userId: { in: userIds } } });
    await prisma.financialAccount.deleteMany({ where: { userId: { in: userIds } } });
    await prisma.user.deleteMany({ where: { id: { in: userIds } } });
    await prisma.appConfigChange.deleteMany({ where: { id: { in: changeIds } } });
    await removeStaff(prisma, staffActorId);
    await app?.close();
  });

  const read = async (query = '') => {
    const response = await fetch(`${base}/api/admin/overview${query}`, { headers: { Authorization: `Bearer ${staffToken}` } });
    expect(response.status).toBe(200);
    expect(response.headers.get('cache-control')).toBe('no-store');
    return (await response.json()) as Overview;
  };
  const addUser = async (createdAt: Date) => {
    const id = randomUUID();
    userIds.push(id);
    await prisma.user.create({ data: { id, email: `overview-${id}@example.test`, defaultCurrencyCode: 'VND', createdAt } });
    return id;
  };

  it('counts users, new users, active users and today/yesterday transactions from the database', async () => {
    const before = await read();
    const now = new Date();
    const fresh = await addUser(now);
    await addUser(new Date(now.getTime() - 20 * DAY)); // old: total only
    await prisma.authSession.create({
      data: { userId: fresh, tokenHash: randomBytes(32).toString('hex'), expiresAt: new Date(now.getTime() + DAY), lastUsedAt: now },
    });
    const account = await prisma.financialAccount.create({
      data: { userId: fresh, clientId: randomUUID(), name: 'Ví', type: 'cash', currencyCode: 'VND', initialBalanceMinor: 0n },
    });
    const tx = (createdAt: Date, deletedAt: Date | null = null) =>
      prisma.transaction.create({
        data: {
          userId: fresh, accountId: account.id, clientId: randomUUID(), type: 'expense', amountMinor: -1000n,
          currencyCode: 'VND', occurredOn: new Date('2026-11-02T00:00:00.000Z'), createdAt, deletedAt,
        },
      });
    const todayStart = vnDayStart(now);
    await tx(now);
    await tx(now, now); // deleted: not counted
    await tx(new Date(todayStart.getTime() - 60_000)); // last minute of yesterday (Vietnam)

    const after = await read();
    expect(after.users.total - before.users.total).toBe(2);
    expect(after.users.newLast7Days - before.users.newLast7Days).toBe(1);
    expect(after.users.activeLast30Days - before.users.activeLast30Days).toBe(1);
    expect(after.transactions.today - before.transactions.today).toBe(1);
    expect(after.transactions.yesterday - before.transactions.yesterday).toBe(1);

    expect(after.newUsersPerDay).toHaveLength(30);
    const last = after.newUsersPerDay.at(-1)!;
    expect(last.date).toBe(new Date(todayStart.getTime() + 7 * 3_600_000).toISOString().slice(0, 10));
    expect(last.count - before.newUsersPerDay.at(-1)!.count).toBe(1);
    // Nothing but counts: no ids or emails leak into the response.
    expect(JSON.stringify(after)).not.toContain(fresh);
  });

  it('fills every day of the window and lists the latest config changes', async () => {
    const week = await read('?days=7');
    expect(week.newUsersPerDay).toHaveLength(7);
    expect(week.newUsersPerDay.every((d) => Number.isInteger(d.count) && d.count >= 0)).toBe(true);

    const change = await prisma.appConfigChange.create({
      data: { kind: 'value', key: 'budget.defaultAlertThresholds', before: [80, 100], after: [70, 90, 100], actorId: randomUUID() },
    });
    changeIds.push(change.id);
    const { recentConfigChanges } = await read();
    expect(recentConfigChanges.length).toBeLessThanOrEqual(3);
    expect(recentConfigChanges[0]).toMatchObject({ kind: 'value', key: 'budget.defaultAlertThresholds', before: [80, 100], after: [70, 90, 100] });

    expect((await fetch(`${base}/api/admin/overview?days=14`, { headers: { Authorization: `Bearer ${staffToken}` } })).status).toBe(400);
    expect((await fetch(`${base}/api/admin/overview`)).status).toBe(401);
  });
});
