import { randomBytes, randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { configureHttp } from '../src/core/http/configure-http';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { AdminAuditModule } from '../src/modules/admin-audit/admin-audit.module';
import { AuthCrypto } from '../src/modules/auth/infrastructure/auth-crypto';
import { AuthMailWorker } from '../src/modules/auth/infrastructure/auth-mail.worker';
import { StaffSessionModule } from '../src/modules/staff-auth/staff-session.module';
import { purgeAuditEvents } from './support/audit-purge';
import { removeStaff } from './support/staff-session';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

describe('BE-P7-E03 web admin sign-in with email + password (HTTP + PostgreSQL)', () => {
  const staffId = randomUUID();
  const email = `owner-${staffId}@example.test`;
  const password = 'correct horse battery 42';
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          AUTH_SECRET_KEY: randomBytes(32).toString('hex'), NODE_ENV: 'test', MAIL_PROVIDER: 'smtp',
          SMTP_HOST: 'localhost', SMTP_PORT: '1025', MAIL_FROM: 'noreply@example.test',
        })] }),
        PrismaModule, StaffSessionModule, AdminAuditModule,
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    configureHttp(app);
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    await app.get(AuthMailWorker).onModuleDestroy();
    await prisma.staffAccount.create({
      data: { id: staffId, email, passwordHash: await app.get(AuthCrypto).hashPassword(password) },
    });
  });

  const clean = async () => {
    await prisma.authRateLimit.deleteMany();
    await prisma.staffSession.deleteMany({ where: { staffId } });
    await purgeAuditEvents(prisma, { action: { in: ['staff.sign_in', 'staff.sign_out'] } });
  };
  beforeEach(clean);
  afterAll(async () => {
    if (prisma) await clean();
    await removeStaff(prisma, staffId);
    await app?.close();
  });

  const signIn = (body: unknown) =>
    fetch(`${base}/api/admin/sessions`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
  const withToken = (token: string, path: string, method = 'GET') =>
    fetch(`${base}/api/admin/${path}`, { method, headers: { Authorization: `Bearer ${token}` } });

  it('signs in with email + password, works on admin endpoints, and signs out for good', async () => {
    const response = await signIn({ email: `  ${email.toUpperCase()} `, password });
    expect(response.status).toBe(201);
    expect(response.headers.get('cache-control')).toBe('no-store');
    const body = (await response.json()) as { token: string; expiresAt: string; email: string };
    expect(body.token).toMatch(/^[a-f0-9]{64}$/);
    expect(body.email).toBe(email);
    const hours = (Date.parse(body.expiresAt) - Date.now()) / 3_600_000;
    expect(hours).toBeGreaterThan(7.9);
    expect(hours).toBeLessThanOrEqual(8);

    const stored = await prisma.staffSession.findMany({ where: { staffId } });
    expect(stored).toHaveLength(1);
    expect(JSON.stringify(stored)).not.toContain(body.token);

    const current = await withToken(body.token, 'sessions/current');
    expect(current.status).toBe(200);
    expect(await current.json()).toMatchObject({ email });
    expect((await withToken(body.token, 'audit-events')).status).toBe(200);

    expect((await withToken(body.token, 'sessions/current', 'DELETE')).status).toBe(204);
    expect((await withToken(body.token, 'audit-events')).status).toBe(401);

    const events = await prisma.auditEvent.findMany({
      where: { action: { in: ['staff.sign_in', 'staff.sign_out'] } },
      orderBy: { occurredAt: 'asc' },
    });
    expect(events.map((e) => [e.action, e.outcome, e.actorType, e.actorId])).toEqual([
      ['staff.sign_in', 'success', 'staff', staffId],
      ['staff.sign_out', 'success', 'staff', staffId],
    ]);
  });

  it('rejects a wrong password or unknown email the same way and audits it without the password', async () => {
    const wrong = await signIn({ email, password: 'not the password 1' });
    const unknown = await signIn({ email: 'nobody@example.test', password });
    for (const response of [wrong, unknown]) {
      expect(response.status).toBe(401);
      expect(await response.json()).toEqual({ error: { code: 'STAFF_AUTH_INVALID', message: 'Staff authentication failed' } });
    }
    const events = await prisma.auditEvent.findMany({ where: { action: 'staff.sign_in' } });
    expect(events.map((e) => [e.outcome, e.actorType, e.actorId])).toEqual([
      ['failure', 'system', null],
      ['failure', 'system', null],
    ]);
    expect(await prisma.staffSession.count({ where: { staffId } })).toBe(0);
  });

  it('ends a session after 8 hours', async () => {
    const { token } = (await (await signIn({ email, password })).json()) as { token: string };
    await prisma.staffSession.updateMany({ where: { staffId }, data: { expiresAt: new Date(Date.now() - 1) } });
    expect((await withToken(token, 'sessions/current')).status).toBe(401);
  });

  it('blocks an email after 5 attempts in 15 minutes, even with the right password', async () => {
    for (let i = 0; i < 5; i += 1) expect((await signIn({ email, password: `guess number ${i}` })).status).toBe(401);
    const limited = await signIn({ email, password });
    expect(limited.status).toBe(429);
    expect(Number(limited.headers.get('retry-after'))).toBeGreaterThan(0);
    expect(await prisma.staffSession.count({ where: { staffId } })).toBe(0);
  });
});
