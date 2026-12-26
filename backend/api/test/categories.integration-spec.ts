import { PrismaCategoryRepository } from '../src/modules/categories/infrastructure/prisma-category.repository';
import { PrismaProfileRepository } from '../src/modules/profile/infrastructure/prisma-profile.repository';
import { CategoryModule } from '../src/modules/categories/category.module';
import { Prisma } from '@prisma/client';
import { TransactionModule } from '../src/modules/transactions/transaction.module';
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

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

describe('BE-P1-006 HTTP + PostgreSQL', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;
  let owner: string;
  let other: string;
  let token: string;
  let otherToken: string;
  let logs = '';
  const fixtureUsers: string[] = [];
  const stream = new Writable({ write(chunk, _encoding, callback) { logs += chunk.toString(); callback(); } });

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          AUTH_SECRET_KEY: randomBytes(32).toString('hex'), NODE_ENV: 'test', MAIL_PROVIDER: 'smtp',
          SMTP_HOST: 'localhost', SMTP_PORT: '1025', MAIL_FROM: 'noreply@example.test',
        })] }),
        LoggerModule.forRoot({ pinoHttp: [{ serializers: { req: httpRequestSerializer }, redact: pinoRedactOptions }, stream] }),
        PrismaModule, FinancialAccountModule, TransactionModule, CategoryModule,
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true }));
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    await app.get(AuthMailWorker).onModuleDestroy();
    await prisma.currency.upsert({ where: { code: 'USD' }, create: { code: 'USD', minorDigits: 2, name: 'US Dollar' }, update: {} });
  });
  async function user() {
    const id = randomUUID();
    fixtureUsers.push(id);
    await prisma.user.create({ data: { id, email: `${id}@example.test`, defaultCurrencyCode: 'VND' } });
    const bearer = randomBytes(32).toString('hex');
    await prisma.authSession.create({ data: { userId: id, tokenHash: createHash('sha256').update(bearer).digest('hex'), expiresAt: new Date(Date.now() + 60000) } });
    return { id, bearer };
  }
  beforeEach(async () => {
    const first = await user(); const second = await user();
    owner = first.id; token = first.bearer; other = second.id; otherToken = second.bearer;
    logs = '';
  });
  afterAll(async () => {
    if (prisma) {
      await prisma.transactionTag.deleteMany({ where: { transaction: { userId: { in: fixtureUsers } } } });
      await prisma.transaction.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.fxQuote.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.tag.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.category.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.financialAccount.deleteMany({ where: { userId: { in: fixtureUsers } } });
      await prisma.user.deleteMany({ where: { id: { in: fixtureUsers } } });
    }
    await app?.close();
  });
  async function request(method = 'GET', path = '/categories', body?: object, bearer = token) {
    const res = await fetch(`${base}/api/v1${path}`, { method,
      headers: { 'Content-Type': 'application/json', ...(bearer ? { Authorization: `Bearer ${bearer}` } : {}),
        ...(path === '/transactions' && method === 'POST' ? { 'Idempotency-Key': (body as { legs: { clientId: string }[] }).legs[0].clientId } : {}) },
      body: body ? JSON.stringify(body) : undefined });
    const text = await res.text();
    expect(res.headers.get('cache-control')).toBe('no-store');
    return { status: res.status, body: text ? JSON.parse(text) : undefined };
  }
  async function category(name = 'Private category', parentId?: string, bearer = token) {
    const result = await request('POST', '/categories', { clientId: randomUUID(), name, parentId }, bearer);
    expect(result.status).toBe(201); return result.body;
  }
  async function expense(categoryId: string) {
    const wallet = await prisma.financialAccount.create({ data: { userId: owner, clientId: randomUUID(), name: 'Private wallet', type: 'cash', currencyCode: 'VND', initialBalanceMinor: 0n } });
    return { type: 'expense', categoryId, occurredOn: '2026-09-25', notes: 'Private note', legs: [
      { clientId: randomUUID(), accountId: wallet.id, currencyCode: 'VND', amountMinor: '-9007199254740993' }] };
  }
  it('GET is read-only; bootstraps once concurrently and never recreates edited/deleted defaults', async () => {
    expect((await request()).body.total).toBe(0);
    expect((await prisma.user.findUniqueOrThrow({ where: { id: owner } })).categoriesInitializedAt).toBeNull();
    const custom = await category();
    expect(custom.kind).toBe('both');
    const responses = await Promise.all([request('POST', '/categories/defaults'), request('POST', '/categories/defaults')]);
    expect(responses.map(r => r.status)).toEqual([204, 204]);
    const all = (await request('GET', '/categories?pageSize=100')).body;
    expect(all.total).toBe(27); expect(all.items.filter((c: { isSystem: boolean }) => c.isSystem)).toHaveLength(26);
    expect(JSON.stringify(all)).not.toContain(owner);
    const bills = all.items.find((c: { name: string }) => c.name === 'Hóa đơn');
    const utilities = all.items.filter((c: { name: string }) => ['Điện nước', 'Internet', 'Điện thoại'].includes(c.name));
    expect(utilities).toHaveLength(3);
    expect(utilities.every((c: { parentId: string }) => c.parentId === bills.id)).toBe(true);
    expect(all.items.find((c: { name: string }) => c.name === 'Lương').kind).toBe('income');
    expect(all.items.find((c: { name: string }) => c.name === 'Quà tặng').kind).toBe('both');
    const ownerRow = await prisma.user.findUniqueOrThrow({ where: { id: owner } });
    expect(ownerRow.categoriesInitializedAt).not.toBeNull();
    expect(ownerRow.categoriesSupplementedAt).not.toBeNull();
    const food = all.items.find((c: { name: string }) => c.name === 'Ăn uống');
    const travel = all.items.find((c: { name: string }) => c.name === 'Du lịch');
    expect((await request('DELETE', `/categories/${food.id}?version=1`)).status).toBe(204);
    expect((await request('PATCH', `/categories/${travel.id}`, { version: 1, name: 'Renamed' })).status).toBe(200);
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    expect((await request('GET', '/categories?pageSize=100')).body.total).toBe(26);
    expect((await request('GET', `/categories/${travel.id}`)).body.name).toBe('Renamed');
    expect((await prisma.user.findUniqueOrThrow({ where: { id: owner } })).version).toBe(1);
  });
  it('supplements an already-bootstrapped account once without overwriting edits or duplicates', async () => {
    const legacy = [
      ['Ăn uống', 'food'], ['Đi lại', 'transport'], ['Nhà ở', 'housing'], ['Hóa đơn', 'bills'],
      ['Mua sắm', 'shopping'], ['Sức khỏe', 'health'], ['Giáo dục', 'education'], ['Giải trí', 'entertainment'],
      ['Gia đình', 'family'], ['Quà tặng', 'gifts'], ['Du lịch', 'travel'], ['Lương', 'salary'],
      ['Thưởng', 'bonus'], ['Thu nhập khác', 'other_income'], ['Chi khác', 'other_expense'],
    ] as const;
    for (const [name, iconToken] of legacy) {
      await prisma.category.create({ data: { userId: owner, clientId: randomUUID(), name, iconToken, isSystem: true } });
    }
    await prisma.user.update({ where: { id: owner }, data: { categoriesInitializedAt: new Date() } });
    await category('Cà phê');
    expect((await request('PATCH', `/categories/${(await prisma.category.findFirstOrThrow({ where: { userId: owner, name: 'Ăn uống' } })).id}`,
      { version: 1, name: 'Ăn ngoài' })).status).toBe(200);
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    const first = (await request('GET', '/categories?pageSize=100')).body;
    expect(first.total).toBe(26);
    expect(first.items.filter((c: { name: string }) => c.name === 'Cà phê')).toHaveLength(1);
    expect(first.items.find((c: { name: string }) => c.name === 'Ăn ngoài').kind).toBe('both');
    expect(first.items.find((c: { name: string }) => c.name === 'Lương').kind).toBe('income');
    const bills = first.items.find((c: { name: string }) => c.name === 'Hóa đơn');
    expect(first.items.find((c: { name: string }) => c.name === 'Internet').parentId).toBe(bills.id);
    expect((await prisma.user.findUniqueOrThrow({ where: { id: owner } })).categoriesSupplementedAt).not.toBeNull();
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    expect((await request('GET', '/categories?pageSize=100')).body.total).toBe(26);
    expect(logs).not.toContain('Cà phê'); expect(logs).not.toContain('Ăn ngoài');
  });
  it('places utility defaults at root when Hóa đơn is missing before supplement', async () => {
    for (const [name, iconToken] of [
      ['Ăn uống', 'food'], ['Đi lại', 'transport'], ['Nhà ở', 'housing'], ['Mua sắm', 'shopping'],
      ['Sức khỏe', 'health'], ['Giáo dục', 'education'], ['Giải trí', 'entertainment'], ['Gia đình', 'family'],
      ['Quà tặng', 'gifts'], ['Du lịch', 'travel'], ['Lương', 'salary'], ['Thưởng', 'bonus'],
      ['Thu nhập khác', 'other_income'], ['Chi khác', 'other_expense'],
    ] as const) {
      await prisma.category.create({ data: { userId: owner, clientId: randomUUID(), name, iconToken, isSystem: true } });
    }
    await prisma.user.update({ where: { id: owner }, data: { categoriesInitializedAt: new Date() } });
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    const all = (await request('GET', '/categories?pageSize=100')).body;
    for (const name of ['Điện nước', 'Internet', 'Điện thoại']) {
      expect(all.items.find((c: { name: string }) => c.name === name).parentId).toBeNull();
    }
  });
  it('MOB-P6-023: default categories follow the account language; renamed and own ones stay', async () => {
    await prisma.user.update({ where: { id: owner }, data: { locale: 'en' } });
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    const list = async () => (await request('GET', '/categories?pageSize=100')).body.items as Array<{ id: string; name: string; parentId: string | null; version: number }>;
    let all = await list();
    const named = (name: string) => all.find(c => c.name === name)!;
    expect(named('Internet').parentId).toBe(named('Bills').id);
    expect(named('Food & drinks').version).toBe(1);
    expect(all.some(c => c.name === 'Ăn uống')).toBe(false);
    const food = named('Food & drinks'); const travel = named('Travel');
    await request('PATCH', `/categories/${travel.id}`, { version: 1, name: 'Trips' });
    await category('Của tôi');
    await prisma.user.update({ where: { id: owner }, data: { locale: 'vi' } });
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    all = await list();
    expect(all.find(c => c.id === food.id)).toMatchObject({ name: 'Ăn uống', version: 2 });
    expect(all.find(c => c.id === travel.id)!.name).toBe('Trips');
    expect(named('Của tôi')).toBeDefined();
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    expect((await list()).find(c => c.id === food.id)!.version).toBe(2);
  });
  it('MOB-P6-023: saving a new language renames the defaults at once', async () => {
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    const profiles = new PrismaProfileRepository(prisma);
    const current = (await profiles.find(owner))!;
    await profiles.update(owner, {
      locale: 'en', currency: undefined, timezone: current.timezone, version: current.version,
    } as never);
    const names = (await prisma.category.findMany({ where: { userId: owner } })).map(c => c.name);
    expect(names).toContain('Food & drinks');
    expect(names).not.toContain('Ăn uống');
  });
  it('DS-P2-003: two levels, kind from the tab or the parent, palette colours only', async () => {
    const food = (await request('POST', '/categories', { clientId: randomUUID(), name: 'Ăn uống riêng', kind: 'expense' })).body;
    expect(food.kind).toBe('expense');
    const snack = (await request('POST', '/categories', { clientId: randomUUID(), name: 'Ăn vặt', parentId: food.id, kind: 'income' })).body;
    expect(snack.kind).toBe('expense');
    expect((await request('POST', '/categories', { clientId: randomUUID(), name: 'Sâu', parentId: snack.id })).status).toBe(400);
    const salary = (await request('POST', '/categories', { clientId: randomUUID(), name: 'Lương riêng', kind: 'income' })).body;
    expect((await request('PATCH', `/categories/${food.id}`, { version: 1, parentId: salary.id })).status).toBe(409);
    const moved = await request('PATCH', `/categories/${snack.id}`, { version: 1, parentId: salary.id });
    expect(moved.body).toMatchObject({ parentId: salary.id, kind: 'income' });
    expect((await request('PATCH', `/categories/${snack.id}`, { version: 2, parentId: null })).body).toMatchObject({ parentId: null, kind: 'income' });
    expect((await request('GET', '/categories/options')).body.colorTokens).toHaveLength(20);
    expect((await request('POST', '/categories', { clientId: randomUUID(), name: 'Đỏ', colorToken: 'color.semantic.danger' })).status).toBe(400);
    expect((await request('POST', '/categories', { clientId: randomUUID(), name: 'Hồng', colorToken: 'color.category.pink', iconToken: 'pets' })).status).toBe(201);
    const legacy = await prisma.category.create({ data: { userId: owner, clientId: randomUUID(), name: 'Cũ', colorToken: 'color.semantic.danger' } });
    expect((await request('PATCH', `/categories/${legacy.id}`, { version: 1, name: 'Cũ hơn', colorToken: 'color.semantic.danger' })).status).toBe(200);
    expect((await request('PATCH', `/categories/${legacy.id}`, { version: 2, colorToken: 'color.neutral.text' })).status).toBe(400);
  });
  it('MOB-P6-023: a subcategory takes its parent colour and keeps following it', async () => {
    const food = (await request('POST', '/categories', { clientId: randomUUID(), name: 'Đồ ăn', colorToken: 'color.category.pink', iconToken: 'emoji:🍜' })).body;
    expect(food.iconToken).toBe('emoji:🍜');
    const body = { clientId: randomUUID(), name: 'Bún', parentId: food.id, colorToken: 'color.category.lime', iconToken: 'emoji:👨‍👩‍👧' };
    const child = await request('POST', '/categories', body);
    expect(child.body).toMatchObject({ colorToken: 'color.category.pink', iconToken: 'emoji:👨‍👩‍👧' });
    expect((await request('POST', '/categories', body)).body.id).toBe(child.body.id);
    await request('PATCH', `/categories/${food.id}`, { version: 1, colorToken: 'color.category.olive' });
    expect((await request('GET', `/categories/${child.body.id}`)).body).toMatchObject({ colorToken: 'color.category.olive', version: 1 });
    expect((await request('PATCH', `/categories/${child.body.id}`, { version: 1, colorToken: 'color.category.lime' })).body.colorToken).toBe('color.category.olive');
    const loose = (await request('POST', '/categories', { clientId: randomUUID(), name: 'Trà', colorToken: 'color.category.gray' })).body;
    expect((await request('PATCH', `/categories/${loose.id}`, { version: 1, parentId: food.id })).body.colorToken).toBe('color.category.olive');
  });
  it('DS-P2-003: refreshes icons of untouched defaults once', async () => {
    await prisma.user.update({ where: { id: owner }, data: { categoriesInitializedAt: new Date(), categoriesSupplementedAt: new Date() } });
    const make = (name: string, iconToken: string, isSystem = true) =>
      prisma.category.create({ data: { userId: owner, clientId: randomUUID(), name, iconToken, isSystem } });
    const [coffee, edited, custom] = [await make('Cà phê', 'food'), await make('Internet', 'gifts'), await make('Đầu tư', 'other_income', false)];
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    expect(await prisma.category.findUniqueOrThrow({ where: { id: coffee.id } })).toMatchObject({ iconToken: 'coffee', version: 2 });
    expect((await prisma.category.findUniqueOrThrow({ where: { id: edited.id } })).iconToken).toBe('gifts');
    expect((await prisma.category.findUniqueOrThrow({ where: { id: custom.id } })).iconToken).toBe('other_income');
    await prisma.category.update({ where: { id: coffee.id }, data: { iconToken: 'food' } });
    expect((await request('POST', '/categories/defaults')).status).toBe(204);
    expect((await prisma.category.findUniqueOrThrow({ where: { id: coffee.id } })).iconToken).toBe('food');
  });
  it('enforces session, ownership, safe errors and no-store on every route', async () => {
    const c = await category();
    for (const [method, path, body] of [
      ['GET', '/categories', undefined], ['GET', '/categories/recent', undefined], ['GET', '/categories/options', undefined],
      ['POST', '/categories/defaults', undefined], ['POST', '/categories', { clientId: randomUUID(), name: 'x' }],
      ['GET', `/categories/${c.id}`, undefined], ['PATCH', `/categories/${c.id}`, { version: 1, name: 'x' }],
      ['DELETE', `/categories/${c.id}?version=1`, undefined],
    ] as const) expect((await request(method, path, body, '')).status).toBe(401);
    for (const [method, path, body] of [
      ['GET', `/categories/${c.id}`, undefined], ['PATCH', `/categories/${c.id}`, { version: 1, archived: true }],
      ['DELETE', `/categories/${c.id}?version=1`, undefined], ['GET', `/categories?parentId=${c.id}`, undefined],
    ] as const) expect((await request(method, path, body, otherToken)).status).toBe(404);
    expect((await request('POST', '/categories', { clientId: randomUUID(), name: 'x', parentId: c.id }, otherToken)).status).toBe(404);
    expect((await request('GET', '/categories', undefined, otherToken)).body.total).toBe(0);
    expect(logs).not.toContain('Private category'); expect(logs).not.toContain(token);
  });
  it('supports custom metadata, normalized replay, conflicts and concurrent create/update', async () => {
    const dto = { clientId: randomUUID(), name: ' Custom ', colorToken: 'color.brand.primary', iconToken: 'food' };
    const results = await Promise.all([request('POST', '/categories', dto), request('POST', '/categories', dto)]);
    expect(results.map(r => r.status).sort()).toEqual([200, 201]);
    const c = results[0].body;
    expect(c.name).toBe('Custom'); expect(c.isSystem).toBe(false);
    expect((await request('POST', '/categories', { ...dto, name: 'Changed' })).status).toBe(409);
    const changes = await Promise.all([request('PATCH', `/categories/${c.id}`, { version: 1, name: 'A' }), request('PATCH', `/categories/${c.id}`, { version: 1, name: 'B' })]);
    expect(changes.map(r => r.status).sort()).toEqual([200, 409]);
    for (const patch of [{ colorToken: '#5680E9' }, { iconToken: 'unknown' }, { name: ' ' }, { isSystem: true }, { userId: other }, { groupId: randomUUID() }]) {
      const result = await request('POST', '/categories', { clientId: randomUUID(), name: 'Private invalid name', ...patch });
      expect(result.status).toBe(400); expect(JSON.stringify(result.body)).not.toContain('Private invalid name');
    }
    expect((await request('GET', '/categories/options')).body.iconTokens).toHaveLength(36);
  });
  it('enforces tree cycles, archive order, restore order and child deletion guard', async () => {
    const root = await category('Root'); const child = await category('Child', root.id);
    // Three levels exist only in data saved before DS-P2-003; the API no longer creates them.
    const leaf = (await request('GET', `/categories/${(await prisma.category.create({ data: { userId: owner, clientId: randomUUID(), name: 'Leaf', parentId: child.id } })).id}`)).body;
    expect((await request('PATCH', `/categories/${root.id}`, { version: 1, parentId: leaf.id })).status).toBe(400);
    expect((await request('PATCH', `/categories/${root.id}`, { version: 1, archived: true })).status).toBe(409);
    expect((await request('DELETE', `/categories/${root.id}?version=1`)).status).toBe(409);
    for (const c of [leaf, child, root]) expect((await request('PATCH', `/categories/${c.id}`, { version: 1, archived: true })).status).toBe(200);
    expect((await request('DELETE', `/categories/${root.id}?version=2`)).status).toBe(409);
    expect((await request('PATCH', `/categories/${leaf.id}`, { version: 2, archived: false })).status).toBe(409);
    expect((await request('POST', '/categories', { clientId: randomUUID(), name: 'New', parentId: root.id })).status).toBe(409);
    expect((await request('PATCH', `/categories/${leaf.id}`, { version: 2, parentId: null, archived: false })).status).toBe(200);
    expect((await request('GET', '/categories?status=archived&pageSize=1&page=2')).body.total).toBe(2);
    expect((await request('GET', '/categories?parentId=root&status=all')).body.total).toBe(2);
    expect((await request('GET', `/categories?parentId=${root.id}&status=all`)).body.items[0].id).toBe(child.id);
  });
  it('DS-P2-003: usage counts active and deleted transactions for the owner only', async () => {
    const snack = await category('Ăn vặt');
    expect((await request('GET', `/categories/${snack.id}/usage`)).body).toEqual({ transactionCount: 0 });
    const first = await request('POST', '/transactions', await expense(snack.id));
    expect(first.status).toBe(201);
    await request('POST', '/transactions', await expense(snack.id));
    await prisma.transaction.updateMany({ where: { id: first.body.legs[0].id }, data: { deletedAt: new Date() } });
    expect((await request('GET', `/categories/${snack.id}/usage`)).body).toEqual({ transactionCount: 2 });
    expect((await request('GET', `/categories/${snack.id}/usage`, undefined, otherToken)).status).toBe(404);
    expect((await request('GET', `/categories/${randomUUID()}/usage`)).status).toBe(404);
  });
  it('moves active/deleted transactions atomically, preserves balances/tags and invalidates old versions', async () => {
    const source = await category(), target = await category('Target');
    const input = await expense(source.id);
    const active = (await request('POST', '/transactions', input)).body.legs[0];
    const second = (await request('POST', '/transactions', { ...input, legs: [{ ...input.legs[0], clientId: randomUUID() }] })).body.legs[0];
    expect((await request('DELETE', `/transactions/${second.id}?version=1`)).status).toBe(204);
    const before = await prisma.transaction.findMany({ where: { userId: owner }, orderBy: { id: 'asc' } });
    const balance = (await request('GET', `/financial-accounts/${input.legs[0].accountId}`)).body.balanceMinor;
    expect((await request('DELETE', `/categories/${source.id}?version=1`)).status).toBe(409);
    expect((await request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${source.id}`)).status).toBe(400);
    expect((await request('PATCH', `/categories/${target.id}`, { version: 1, archived: true })).status).toBe(200);
    expect((await request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${target.id}`)).status).toBe(409);
    expect((await request('PATCH', `/categories/${target.id}`, { version: 2, archived: false })).status).toBe(200);
    const foreign = await category('Other', undefined, otherToken);
    expect((await request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${foreign.id}`)).status).toBe(404);
    const tag = await prisma.tag.create({ data: { userId: owner, clientId: randomUUID(), name: 'Private tag' } });
    await prisma.transactionTag.create({ data: { transactionId: active.id, tagId: tag.id } });
    expect((await request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${target.id}`)).status).toBe(204);
    const after = await prisma.transaction.findMany({ where: { userId: owner }, orderBy: { id: 'asc' } });
    after.forEach((row, i) => {
      expect(row.categoryId).toBe(target.id); expect(row.version).toBe(before[i].version + 1);
      expect({ ...row, categoryId: before[i].categoryId, version: before[i].version, updatedAt: before[i].updatedAt }).toEqual(before[i]);
    });
    expect(await prisma.transactionTag.count({ where: { transactionId: active.id } })).toBe(1);
    expect((await request('GET', `/financial-accounts/${input.legs[0].accountId}`)).body.balanceMinor).toBe(balance);
    expect((await request('PATCH', `/transactions/${active.id}`, { version: 1, notes: 'Stale' })).status).toBe(409);
    expect((await request('PATCH', `/transactions/${second.id}`, { version: 3, deleted: false })).status).toBe(200);
    expect((await request('GET', `/categories/${source.id}`)).status).toBe(404);
    expect(logs).not.toContain('Private note'); expect(logs).not.toContain('9007199254740993');
  });
  it('rolls back transfer on transaction version overflow', async () => {
    const source = await category(), target = await category('Target');
    const input = await expense(source.id);
    const tx = (await request('POST', '/transactions', input)).body.legs[0];
    await prisma.transaction.update({ where: { id: tx.id }, data: { version: 2147483647 } });
    expect((await request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${target.id}`)).status).toBe(409);
    expect((await prisma.transaction.findUniqueOrThrow({ where: { id: tx.id } })).categoryId).toBe(source.id);
    expect((await request('GET', `/categories/${source.id}`)).status).toBe(200);
  });
  it('recent excludes archived/deleted/foreign categories, deduplicates, orders by creation and limits to ten', async () => {
    const ids: string[] = [];
    for (let i = 0; i < 12; i++) {
      const c = await category(`C${i}`); ids.push(c.id);
      const input = await expense(c.id);
      const tx = (await request('POST', '/transactions', input)).body.legs[0];
      await prisma.transaction.update({ where: { id: tx.id }, data: { createdAt: new Date(Date.UTC(2026, 0, i + 1)) } });
    }
    expect((await request('GET', '/categories/recent')).body.items.map((c: { id: string }) => c.id)).toEqual(ids.slice(2).reverse());
    expect((await request('PATCH', `/categories/${ids[11]}`, { version: 1, archived: true })).status).toBe(200);
    await prisma.transaction.updateMany({ where: { userId: owner, categoryId: ids[10] }, data: { deletedAt: new Date() } });
    expect((await request('GET', '/categories/recent')).body.items.map((c: { id: string }) => c.id)).toEqual(ids.slice(0, 10).reverse());
    // Repeated use stays distinct, and backdating occurredOn does not hide a
    // newly recorded transaction. Equal createdAt values have stable ID order.
    const repeated = await expense(ids[0]);
    const repeatedRow = (await request('POST', '/transactions', { ...repeated, occurredOn: '2020-01-01' })).body.legs[0];
    const tied = await expense(ids[1]);
    const tiedRow = (await request('POST', '/transactions', tied)).body.legs[0];
    await prisma.transaction.updateMany({ where: { id: { in: [repeatedRow.id, tiedRow.id] } }, data: { createdAt: new Date('2026-09-25T00:00:00Z') } });
    const recent = (await request('GET', '/categories/recent')).body.items.map((c: { id: string }) => c.id);
    expect(recent).toHaveLength(10); expect(new Set(recent).size).toBe(10);
    expect(recent.slice(0, 2)).toEqual(ids.slice(0, 2).sort());
    expect((await request('GET', '/categories/recent', undefined, otherToken)).body.items).toEqual([]);
  });
  it('recent puts the categories used most in the last 90 days first', async () => {
    const often = await category('Often'), latest = await category('Latest'), old = await category('Old');
    const day = 86_400_000;
    for (const [id, daysAgo] of [[often.id, 5], [often.id, 6], [often.id, 7], [latest.id, 1], [old.id, 200], [old.id, 201], [old.id, 202], [old.id, 203]] as const) {
      const row = (await request('POST', '/transactions', await expense(id))).body.legs[0];
      await prisma.transaction.update({ where: { id: row.id }, data: { createdAt: new Date(Date.now() - daysAgo * day) } });
    }
    expect((await request('GET', '/categories/recent')).body.items.map((c: { id: string }) => c.id)).toEqual([often.id, latest.id, old.id]);
  });
  it('rolls back already moved transactions when category deletion fails', async () => {
    const source = await category(), target = await category('Target');
    const tx = (await request('POST', '/transactions', await expense(source.id))).body.legs[0];
    await prisma.$executeRawUnsafe(`CREATE FUNCTION category_delete_fault() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN IF OLD.id = '${source.id}'::uuid THEN RAISE EXCEPTION 'test fault'; END IF; RETURN OLD; END $$`);
    await prisma.$executeRawUnsafe('CREATE TRIGGER category_delete_fault BEFORE DELETE ON "Category" FOR EACH ROW EXECUTE FUNCTION category_delete_fault()');
    try {
      const result = await request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${target.id}`);
      expect(result.status).toBe(503); expect(JSON.stringify(result.body)).not.toContain('test fault');
      const row = await prisma.transaction.findUniqueOrThrow({ where: { id: tx.id } });
      expect(row.categoryId).toBe(source.id); expect(row.version).toBe(1);
      expect((await request('GET', `/categories/${source.id}`)).status).toBe(200);
    } finally {
      await prisma.$executeRawUnsafe('DROP TRIGGER category_delete_fault ON "Category"');
      await prisma.$executeRawUnsafe('DROP FUNCTION category_delete_fault()');
    }
  });
  it('serializes category deletion with transaction creation and competing deletion', async () => {
    const source = await category(), target = await category('Target'), alternate = await category('Alternate');
    const input = await expense(source.id);
    const results = await Promise.all([
      request('POST', '/transactions', input),
      request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${target.id}`),
      request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${alternate.id}`),
    ]);
    expect([201, 400]).toContain(results[0].status);
    expect(results.slice(1).map(r => r.status).sort()).toEqual([204, 404]);
    const rows = await prisma.transaction.findMany({ where: { userId: owner } });
    if (results[0].status === 201) {
      expect(rows).toHaveLength(1);
      expect(rows[0].categoryId).toBe(results[1].status === 204 ? target.id : alternate.id);
      expect(rows[0].version).toBe(2);
    } else expect(rows).toHaveLength(0);
  });
  it.each(['create', 'edit', 'restore'])('serializes archive with transaction %s', async action => {
    const source = await category(); const input = await expense(source.id);
    let id = '';
    if (action !== 'create') {
      id = (await request('POST', '/transactions', input)).body.legs[0].id;
      if (action === 'restore') await request('DELETE', `/transactions/${id}?version=1`);
    }
    const [write, archive] = await Promise.all([
      action === 'create' ? request('POST', '/transactions', input) : request('PATCH', `/transactions/${id}`, action === 'edit' ? { version: 1, notes: 'Edited' } : { version: 2, deleted: false }),
      request('PATCH', `/categories/${source.id}`, { version: 1, archived: true }),
    ]);
    expect(archive.status).toBe(200);
    expect(action === 'create' ? [201, 400] : [200, 400]).toContain(write.status);
    // Once archive commits, every subsequent write must reject the reference.
    expect((await request('POST', '/transactions', { ...input, legs: [{ ...input.legs[0], clientId: randomUUID() }] })).status).toBe(400);
    if (write.status === 400 && action === 'restore') expect((await prisma.transaction.findUniqueOrThrow({ where: { id } })).deletedAt).not.toBeNull();
  });
  it.each(['edit', 'restore'])('serializes delete/replace with transaction %s', async action => {
    const source = await category(), target = await category('Target');
    const id = (await request('POST', '/transactions', await expense(source.id))).body.legs[0].id;
    if (action === 'restore') await request('DELETE', `/transactions/${id}?version=1`);
    const [write, deletion] = await Promise.all([
      request('PATCH', `/transactions/${id}`, action === 'edit' ? { version: 1, notes: 'Edited' } : { version: 2, deleted: false }),
      request('DELETE', `/categories/${source.id}?version=1&replacementCategoryId=${target.id}`),
    ]);
    expect(deletion.status).toBe(204); expect([200, 409]).toContain(write.status);
    const row = await prisma.transaction.findUniqueOrThrow({ where: { id } });
    expect(row.categoryId).toBe(target.id);
    expect(row.version).toBe((action === 'restore' ? 2 : 1) + 1 + (write.status === 200 ? 1 : 0));
  });
  it('retries a category writer with an old snapshot and moves a newly committed transaction', async () => {
    const source = await category(), target = await category('Target');
    const input = await expense(source.id);
    let resume!: () => void, ready!: () => void;
    const paused = new Promise<void>(resolve => { ready = resolve; });
    const release = new Promise<void>(resolve => { resume = resolve; });
    let attempts = 0;
    // Only this repository gets the wrapper. The concurrent HTTP transaction
    // uses the real Prisma instance and can commit while this snapshot waits.
    const wrapped = {
      $transaction: (operation: (tx: Prisma.TransactionClient) => Promise<unknown>, options: object) =>
        prisma.$transaction(async tx => {
          attempts++;
          if (attempts === 1) {
            await tx.user.findUniqueOrThrow({ where: { id: owner } });
            ready(); await release;
          }
          return operation(tx);
        }, options),
    } as unknown as PrismaService;
    const repository = new PrismaCategoryRepository(wrapped);
    const deletion = repository.delete(owner, source.id, 1, target.id);
    await paused;
    try {
      expect((await request('POST', '/transactions', input)).status).toBe(201);
    } finally { resume(); }
    await deletion;
    expect(attempts).toBeGreaterThan(1);
    const row = await prisma.transaction.findFirstOrThrow({ where: { userId: owner } });
    expect(row.categoryId).toBe(target.id); expect(row.version).toBe(2);
  });

});
