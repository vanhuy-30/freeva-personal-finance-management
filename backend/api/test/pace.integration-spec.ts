import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { Writable } from 'node:stream';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { LoggerModule } from 'nestjs-pino';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { FinancialAccountModule } from '../src/modules/financial-accounts/financial-account.module';
import { AuthMailWorker } from '../src/modules/auth/infrastructure/auth-mail.worker';
import { httpRequestSerializer } from '../src/core/logging/http-request.serializer';
import { pinoRedactOptions } from '../src/core/logging/pino-redact';
import { PrismaSpendForecastRepository } from '../src/modules/spend-forecast/infrastructure/prisma-spend-forecast.repository';
import { SpendForecastModule } from '../src/modules/spend-forecast/spend-forecast.module';
import { BudgetModule } from '../src/modules/budgets/budget.module';
import { RecurringModule } from '../src/modules/recurring/recurring.module';
import { SyncModule } from '../src/modules/sync/sync.module';
import { TransactionModule } from '../src/modules/transactions/transaction.module';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

describe('MOB-P6-015 pace HTTP + PostgreSQL', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;
  let owner: string;
  let token: string;
  const fixtureUsers: string[] = [];
  const stream = new Writable({ write(_chunk, _encoding, callback) { callback(); } });

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          AUTH_SECRET_KEY: randomBytes(32).toString('hex'), NODE_ENV: 'test', MAIL_PROVIDER: 'smtp',
          SMTP_HOST: 'localhost', SMTP_PORT: '1025', MAIL_FROM: 'noreply@example.test',
        })] }),
        LoggerModule.forRoot({ pinoHttp: [{ serializers: { req: httpRequestSerializer }, redact: pinoRedactOptions }, stream] }),
        PrismaModule, FinancialAccountModule, TransactionModule, SyncModule, RecurringModule, BudgetModule, SpendForecastModule,
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true }));
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    await app.get(AuthMailWorker).onModuleDestroy();
  });

  async function user() {
    const id = randomUUID();
    fixtureUsers.push(id);
    await prisma.user.create({ data: { id, email: `${id}@example.test`, defaultCurrencyCode: 'VND', timezone: 'Asia/Ho_Chi_Minh' } });
    const bearer = randomBytes(32).toString('hex');
    await prisma.authSession.create({
      data: { userId: id, tokenHash: createHash('sha256').update(bearer).digest('hex'), expiresAt: new Date(Date.now() + 60000) },
    });
    return { id, bearer };
  }

  beforeEach(async () => {
    const first = await user();
    owner = first.id;
    token = first.bearer;
  });

  afterAll(async () => {
    if (prisma) {
      await prisma.budget.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.recurringOccurrence.deleteMany({ where: { rule: { userId: { in: fixtureUsers } } } });
      await prisma.transactionTag.deleteMany({ where: { transaction: { userId: { in: fixtureUsers } } } });
      await prisma.transaction.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.recurringRule.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.fxQuote.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.category.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.financialAccount.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.user.deleteMany({ where: { id: { in: fixtureUsers } } });
    }
    await app?.close();
  });

  async function request(method: string, path: string, body?: object, bearer = token, headers: Record<string, string> = {}) {
    const res = await fetch(`${base}/api/v1${path}`, {
      method,
      headers: {
        'Content-Type': 'application/json',
        ...(bearer ? { Authorization: `Bearer ${bearer}` } : {}),
        ...headers,
      },
      body: body ? JSON.stringify(body) : undefined,
    });
    const text = await res.text();
    expect(res.headers.get('cache-control')).toBe('no-store');
    return { status: res.status, body: text ? JSON.parse(text) : undefined };
  }

  it('gives both endpoints the same pace; the switch moves the forecast but not the end balance', async () => {
    const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date());
    const account = await prisma.financialAccount.create({
      data: { userId: owner, clientId: randomUUID(), name: 'Ví', type: 'cash', currencyCode: 'VND', initialBalanceMinor: 50_000_000n },
    });
    await request('PUT', '/budgets/current', { limitMinor: '21000000' });
    await prisma.transaction.create({
      data: {
        userId: owner, clientId: randomUUID(), type: 'expense', amountMinor: -400000n, currencyCode: 'VND',
        occurredOn: new Date(`${today}T00:00:00.000Z`), accountId: account.id,
      },
    });
    const clientId = randomUUID();
    const bill = await request('POST', '/recurring-transactions', {
      clientId, type: 'expense', mode: 'remind', name: 'Học phí', unit: 'month', interval: 1, repeat: false,
      amountMinor: '-6000000', currencyCode: 'VND', startDate: today, nextExecutionDate: today,
    }, token, { 'Idempotency-Key': clientId });
    expect(bill.status).toBe(201);

    const budget = (await request('GET', '/budgets/current')).body;
    const forecast = (await request('GET', '/spending-forecast')).body;
    expect(budget.pace).toEqual(forecast.pace);
    expect(budget.pace).toMatchObject({
      currencyCode: 'VND', spentMinor: '400000', upcomingMinor: '6000000', upcomingCountedMinor: '0',
      dues: [{ name: 'Học phí', kind: 'bill', amountMinor: '6000000', date: today }],
      excluded: [{ name: 'Học phí', amountMinor: '6000000' }],
    });
    expect(budget.budget.spentMinor).toBe(budget.pace.spentMinor);

    await prisma.transaction.create({
      data: {
        userId: owner, clientId: randomUUID(), type: 'expense', amountMinor: -999n, currencyCode: 'VND',
        occurredOn: new Date(`${today}T00:00:00.000Z`), accountId: account.id, countsTowardBudget: false,
      },
    });
    const ledger = await new PrismaSpendForecastRepository(prisma as never).ledger(owner, 'VND', today, today);
    expect(ledger.transactions.map(row => row.amountMinor)).toEqual([400000n]);
    await request('PATCH', `/recurring-transactions/${bill.body.id}`, { version: bill.body.version, countsTowardBudget: true });
    const after = (await request('GET', '/budgets/current')).body.pace;
    expect(BigInt(after.forecastMinor) - BigInt(budget.pace.forecastMinor)).toBe(6000000n);
    expect(BigInt(budget.pace.endMinor) - BigInt(after.endMinor)).toBe(999n);
    expect(after.excluded).toEqual([expect.objectContaining({ amountMinor: '999', ruleId: null })]);

    expect((await request('GET', '/budgets/current?on=2020-01-15')).body.pace).toBeNull();
  });

  it('leaves the forecast out of both endpoints when suggestions are off', async () => {
    const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date());
    const account = await prisma.financialAccount.create({
      data: { userId: owner, clientId: randomUUID(), name: 'Ví', type: 'cash', currencyCode: 'VND', initialBalanceMinor: 50_000_000n },
    });
    await request('PUT', '/budgets/current', { limitMinor: '21000000' });
    await prisma.transaction.create({
      data: {
        userId: owner, clientId: randomUUID(), type: 'expense', amountMinor: -400000n, currencyCode: 'VND',
        occurredOn: new Date(`${today}T00:00:00.000Z`), accountId: account.id,
      },
    });
    expect((await request('GET', '/budgets/current')).body.pace.forecastBps).toEqual(expect.any(Number));
    await prisma.user.update({ where: { id: owner }, data: { autoSuggestEnabled: false } });

    const { pace } = (await request('GET', '/budgets/current')).body;
    expect(pace).toMatchObject({ spentMinor: '400000', remainingMinor: '20600000', forecastBps: null, overPercent: null, topCategory: null, dailyRegularMinor: '0' });
    expect((await request('GET', '/spending-forecast')).body).toMatchObject({ forecast: null, pace });
  });

  it('does not count a hand-entered expense linked to a bill as day-to-day spending', async () => {
    const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date());
    const account = await prisma.financialAccount.create({
      data: { userId: owner, clientId: randomUUID(), name: 'Ví', type: 'cash', currencyCode: 'VND', initialBalanceMinor: 50_000_000n },
    });
    const paid = await prisma.transaction.create({
      data: {
        userId: owner, clientId: randomUUID(), type: 'expense', amountMinor: -6_000_000n, currencyCode: 'VND',
        occurredOn: new Date(`${today}T00:00:00.000Z`), accountId: account.id,
      },
    });
    const clientId = randomUUID();
    const bill = await request('POST', '/recurring-transactions', {
      clientId, type: 'expense', mode: 'remind', name: 'Tiền nhà', unit: 'month', interval: 1,
      amountMinor: '-6000000', currencyCode: 'VND', startDate: today, nextExecutionDate: today,
    }, token, { 'Idempotency-Key': clientId });
    const confirmed = await request('POST', `/recurring-transactions/${bill.body.id}/confirm`,
      { version: bill.body.version, occurredOn: today, transactionId: paid.id });
    expect(confirmed.status).toBeLessThan(300);
    expect((await request('GET', '/spending-forecast')).body.pace.dailyRegularMinor).toBe('0');
  });
});
