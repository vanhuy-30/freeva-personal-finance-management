import { randomBytes, randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { configureHttp } from '../src/core/http/configure-http';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { AdminAuditModule } from '../src/modules/admin-audit/admin-audit.module';
import { AdminUserLookupModule } from '../src/modules/admin-user-lookup/admin-user-lookup.module';
import { AuthModule } from '../src/modules/auth/auth.module';
import { AuthCrypto } from '../src/modules/auth/infrastructure/auth-crypto';
import { AuthMailWorker } from '../src/modules/auth/infrastructure/auth-mail.worker';
import { purgeAuditEvents } from './support/audit-purge';
import { removeStaff, seedStaffSession } from './support/staff-session';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

describe('WA-P7-E01 admin: audit log, lock, sign out everywhere (HTTP + PostgreSQL)', () => {
  const staffToken = randomBytes(32).toString('hex');
  const staffActorId = randomUUID();
  const password = 'correct horse battery';
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;
  let userId: string;
  let email: string;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          AUTH_SECRET_KEY: randomBytes(32).toString('hex'), NODE_ENV: 'test', MAIL_PROVIDER: 'smtp',
          SMTP_HOST: 'localhost', SMTP_PORT: '1025', MAIL_FROM: 'noreply@example.test',
        })] }),
        PrismaModule, AuthModule, AdminUserLookupModule, AdminAuditModule,
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    configureHttp(app);
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    await seedStaffSession(prisma, staffActorId, staffToken);
    await app.get(AuthMailWorker).onModuleDestroy();
  });

  beforeEach(async () => {
    await prisma.authRateLimit.deleteMany();
    userId = randomUUID();
    email = `admin-ops-${userId}@example.test`;
    await prisma.user.create({
      data: {
        id: userId, email, defaultCurrencyCode: 'VND',
        passwordHash: await app.get(AuthCrypto).hashPassword(password),
      },
    });
  });

  afterEach(async () => {
    await purgeAuditEvents(prisma, { OR: [{ actorId: { in: [staffActorId, userId] } }, { targetId: userId }] });
    await prisma.user.deleteMany({ where: { id: userId } });
  });
  afterAll(async () => {
    await removeStaff(prisma, staffActorId);
    await app?.close();
  });

  const staff = (path: string, init: RequestInit = {}) =>
    fetch(`${base}/api/admin/${path}`, {
      ...init,
      headers: { Authorization: `Bearer ${staffToken}`, 'Content-Type': 'application/json', ...init.headers },
    });
  const login = (pass = password) =>
    fetch(`${base}/api/v1/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password: pass }),
    });
  const errorCode = async (response: Response) => ((await response.json()) as { error: { code: string } }).error.code;

  it('keeps audit rows append-only unless a test turns on the purge switch', async () => {
    const event = await prisma.auditEvent.create({
      data: { actorType: 'staff', actorId: staffActorId, action: 'staff.user_lookup', targetType: 'user', targetId: userId, outcome: 'success' },
    });
    await expect(prisma.auditEvent.update({ where: { id: event.id }, data: { outcome: 'failure' } })).rejects.toThrow(/append-only/);
    await expect(prisma.auditEvent.delete({ where: { id: event.id } })).rejects.toThrow(/append-only/);
    await expect(prisma.$executeRawUnsafe('TRUNCATE "AuditEvent"')).rejects.toThrow(/append-only/);
    expect(await prisma.auditEvent.count({ where: { id: event.id } })).toBe(1);
  });

  it('shows email and lock state in a lookup, and lists recent lookups without the searched value', async () => {
    const found = await staff('user-lookups', { method: 'POST', body: JSON.stringify({ email }) });
    expect(found.status).toBe(201);
    expect(await found.json()).toMatchObject({ id: userId, emailVerifiedAt: null, lockedAt: null });
    const missing = await staff('user-lookups', { method: 'POST', body: JSON.stringify({ userId: randomUUID() }) });
    expect(missing.status).toBe(404);

    const recent = await staff('user-lookups');
    expect(recent.status).toBe(200);
    const { items } = (await recent.json()) as { items: { by: string; found: boolean }[] };
    expect(items.slice(0, 2)).toEqual([
      expect.objectContaining({ by: 'user_id', found: false }),
      expect.objectContaining({ by: 'email', found: true }),
    ]);
    expect(JSON.stringify(items)).not.toContain(email);
  });

  it('locks: ends every session, refuses sign-in with ACCOUNT_LOCKED only for the right password, then unlocks', async () => {
    const session = await login();
    expect(session.status).toBe(200);
    const { accessToken } = (await session.json()) as { accessToken: string };

    const locked = await staff(`users/${userId}/lock`, { method: 'PUT' });
    expect(locked.status).toBe(200);
    const body = (await locked.json()) as { lockedAt: string | null };
    expect(body.lockedAt).not.toBeNull();
    expect(await prisma.authSession.count({ where: { userId } })).toBe(0);
    const me = await fetch(`${base}/api/v1/sessions`, { headers: { Authorization: `Bearer ${accessToken}` } });
    expect(me.status).toBe(401);

    // Locking again keeps the first lock time.
    const again = (await (await staff(`users/${userId}/lock`, { method: 'PUT' })).json()) as { lockedAt: string };
    expect(again.lockedAt).toBe(body.lockedAt);

    const refused = await login();
    expect(refused.status).toBe(403);
    expect(await errorCode(refused)).toBe('ACCOUNT_LOCKED');
    const wrong = await login('wrong password!!');
    expect(wrong.status).toBe(401);
    expect(await errorCode(wrong)).toBe('INVALID_CREDENTIALS');

    const unlocked = await staff(`users/${userId}/lock`, { method: 'DELETE' });
    expect(unlocked.status).toBe(200);
    expect(((await unlocked.json()) as { lockedAt: null }).lockedAt).toBeNull();
    expect((await login()).status).toBe(200);

    const actions = await prisma.auditEvent.findMany({
      where: { actorId: staffActorId, targetId: userId },
      orderBy: { occurredAt: 'asc' },
      select: { action: true, actorType: true, outcome: true },
    });
    expect(actions.map((a) => a.action)).toEqual(['staff.user_lock', 'staff.user_lock', 'staff.user_unlock']);
    expect(actions.every((a) => a.actorType === 'staff' && a.outcome === 'success')).toBe(true);
  });

  it('signs out everywhere and audits it; unknown users get 404', async () => {
    await login();
    await login();
    expect(await prisma.authSession.count({ where: { userId } })).toBe(2);
    const out = await staff(`users/${userId}/sessions`, { method: 'DELETE' });
    expect(out.status).toBe(204);
    expect(await prisma.authSession.count({ where: { userId } })).toBe(0);
    expect(await prisma.auditEvent.count({ where: { action: 'staff.user_sign_out_all', targetId: userId } })).toBe(1);
    // Signing out leaves the account usable.
    expect((await login()).status).toBe(200);

    expect((await staff(`users/${randomUUID()}/sessions`, { method: 'DELETE' })).status).toBe(404);
    expect((await staff(`users/${randomUUID()}/lock`, { method: 'PUT' })).status).toBe(404);
    expect((await staff('users/not-a-uuid/lock', { method: 'PUT' })).status).toBe(400);
  });

  it('reads the audit log newest first, filtered and paged; staff only', async () => {
    await staff(`users/${userId}/sessions`, { method: 'DELETE' });
    await staff(`users/${userId}/lock`, { method: 'PUT' });
    await staff(`users/${userId}/lock`, { method: 'DELETE' });

    const page = await staff('audit-events?actorType=staff&days=1&pageSize=2');
    expect(page.status).toBe(200);
    const first = (await page.json()) as { total: number; page: number; items: { action: string; actorId: string }[] };
    expect(first.total).toBeGreaterThanOrEqual(3);
    expect(first.items.map((i) => i.action)).toEqual(['staff.user_unlock', 'staff.user_lock']);

    const filtered = (await (await staff('audit-events?action=staff.user_sign_out_all&days=1')).json()) as {
      items: { targetId: string }[];
    };
    expect(filtered.items.some((i) => i.targetId === userId)).toBe(true);

    const byId = (await (await staff(`audit-events?q=${userId.toUpperCase()}&days=1`)).json()) as { total: number };
    expect(byId.total).toBe(3);
    const byKey = (await (await staff('audit-events?q=user_lock&days=1&actorType=staff')).json()) as {
      items: { action: string }[];
    };
    expect(byKey.items.length).toBeGreaterThan(0);
    expect(byKey.items.every((i) => i.action.includes('user_lock'))).toBe(true);

    expect((await staff('audit-events?days=5')).status).toBe(400);
    expect((await fetch(`${base}/api/admin/audit-events`)).status).toBe(401);
  });
});
