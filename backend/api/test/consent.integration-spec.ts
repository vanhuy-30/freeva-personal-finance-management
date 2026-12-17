import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { AuthMailWorker } from '../src/modules/auth/infrastructure/auth-mail.worker';
import { ConsentModule } from '../src/modules/consent/consent.module';
import { CONSENT_VERSION } from '../src/modules/consent/domain/consent';
import { PrismaNotificationRepository } from '../src/modules/notifications/infrastructure/prisma-notification.repository';
import { PrismaAccountRepository } from '../src/modules/account/infrastructure/prisma-account.repository';
import { ProfileModule } from '../src/modules/profile/profile.module';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

describe('BE-P6-005 consent HTTP + PostgreSQL', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;
  const fixtureUsers: string[] = [];

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          AUTH_SECRET_KEY: randomBytes(32).toString('hex'), NODE_ENV: 'test', MAIL_PROVIDER: 'smtp',
          SMTP_HOST: 'localhost', SMTP_PORT: '1025', MAIL_FROM: 'noreply@example.test',
        })] }),
        PrismaModule, ConsentModule, ProfileModule,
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

  afterAll(async () => {
    if (prisma) await prisma.user.deleteMany({ where: { id: { in: fixtureUsers } } });
    await app?.close();
  });

  async function user() {
    const id = randomUUID();
    fixtureUsers.push(id);
    await prisma.user.create({ data: { id, email: `${id}@example.test`, defaultCurrencyCode: 'VND' } });
    const bearer = randomBytes(32).toString('hex');
    const session = await prisma.authSession.create({
      data: { userId: id, tokenHash: createHash('sha256').update(bearer).digest('hex'), expiresAt: new Date(Date.now() + 60_000) },
    });
    return { id, bearer, sessionId: session.id };
  }

  async function call(method: string, path: string, bearer: string, body?: unknown) {
    const res = await fetch(`${base}/api/v1/${path}`, {
      method,
      headers: { Authorization: `Bearer ${bearer}`, ...(body === undefined ? {} : { 'Content-Type': 'application/json' }) },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const text = await res.text();
    return { status: res.status, body: text ? JSON.parse(text) : undefined };
  }

  it('records the first agreement per purpose and mirrors Gợi ý thông minh on the user', async () => {
    const me = await user();
    expect((await call('GET', 'consents', me.bearer)).body.status).toBe('required');

    const granted = await call('PUT', 'consents', me.bearer, { version: CONSENT_VERSION, autoSuggest: false, diagnostics: true });
    expect(granted.status).toBe(200);
    expect(granted.body).toMatchObject({ status: 'active', purposes: { autoSuggest: { granted: false }, diagnostics: { granted: true } } });
    expect((await prisma.user.findUniqueOrThrow({ where: { id: me.id } })).autoSuggestEnabled).toBe(false);
    const rows = await prisma.userConsent.findMany({ where: { userId: me.id } });
    expect(rows.map(r => r.purpose).sort()).toEqual(['auto_suggest', 'core', 'diagnostics']);
    expect(new Set(rows.map(r => r.source))).toEqual(new Set(['first']));

    await call('PUT', 'consents/auto_suggest', me.bearer, { granted: true });
    expect((await prisma.user.findUniqueOrThrow({ where: { id: me.id } })).autoSuggestEnabled).toBe(true);
    expect(await prisma.userConsent.count({ where: { userId: me.id, purpose: 'auto_suggest' } })).toBe(2);
  });

  it('asks again when the consent version differs', async () => {
    const me = await user();
    await prisma.userConsent.create({ data: { userId: me.id, purpose: 'core', granted: true, version: '2020-01', source: 'first' } });
    expect((await call('GET', 'consents', me.bearer)).body.status).toBe('required');
    expect((await call('PUT', 'consents/diagnostics', me.bearer, { granted: true })).status).toBe(409);
  });

  it('withdrawing pauses the account without deleting anything, and allowing again resumes it', async () => {
    const me = await user();
    await call('PUT', 'consents', me.bearer, { version: CONSENT_VERSION, autoSuggest: true, diagnostics: true });
    await prisma.pushToken.create({ data: { userId: me.id, sessionId: me.sessionId, token: `t-${me.id}`, platform: 'android' } });
    expect((await call('GET', 'profile', me.bearer)).status).toBe(200);

    const withdrawn = await call('PUT', 'consents/core', me.bearer, { granted: false });
    expect(withdrawn.body.status).toBe('paused');

    const user_ = await prisma.user.findUniqueOrThrow({ where: { id: me.id } });
    expect(user_.consentPausedAt).not.toBeNull();
    expect(user_.autoSuggestEnabled).toBe(false);
    expect(await prisma.pushToken.count({ where: { userId: me.id } })).toBe(0);
    expect(await prisma.userConsent.count({ where: { userId: me.id, granted: false } })).toBe(3);

    const blocked = await call('GET', 'profile', me.bearer);
    expect(blocked.status).toBe(403);
    expect(blocked.body.error.code).toBe('CONSENT_WITHDRAWN');
    expect((await call('GET', 'consents', me.bearer)).status).toBe(200);
    expect((await new PrismaNotificationRepository(prisma, {} as never).listUsersForEvaluate()).some(u => u.userId === me.id)).toBe(false);

    const again = await call('PUT', 'consents', me.bearer, { version: CONSENT_VERSION, autoSuggest: false, diagnostics: false });
    expect(again.body.status).toBe('active');
    expect((await prisma.user.findUniqueOrThrow({ where: { id: me.id } })).consentPausedAt).toBeNull();
    expect((await call('GET', 'profile', me.bearer)).status).toBe(200);
    expect(await prisma.userConsent.count({ where: { userId: me.id, source: 'reconsent' } })).toBe(3);
  });

  it('deleting the account removes the consent history', async () => {
    const me = await user();
    await call('PUT', 'consents', me.bearer, { version: CONSENT_VERSION, autoSuggest: true, diagnostics: true });
    await prisma.user.delete({ where: { id: me.id } });
    expect(await prisma.userConsent.count({ where: { userId: me.id } })).toBe(0);
  });

  it('finds long-paused accounts to warn, then to delete only after the notice has aged', async () => {
    const repo = new PrismaAccountRepository(prisma);
    const old = await user();
    const fresh = await user();
    const day = 86_400_000;
    const now = Date.now();
    await prisma.user.update({ where: { id: old.id }, data: { consentPausedAt: new Date(now - 340 * day) } });
    await prisma.user.update({ where: { id: fresh.id }, data: { consentPausedAt: new Date(now - 30 * day) } });

    const warn = await repo.findPausedToWarn(new Date(now - 335 * day), 500);
    expect(warn.map(a => a.id)).toContain(old.id);
    expect(warn.map(a => a.id)).not.toContain(fresh.id);

    // Past 12 months but never warned: not deleted.
    await prisma.user.update({ where: { id: old.id }, data: { consentPausedAt: new Date(now - 400 * day) } });
    const purgeArgs = [new Date(now - 365 * day), new Date(now - 30 * day), 500] as const;
    expect(await repo.findPausedToPurge(...purgeArgs)).not.toContain(old.id);

    // Warned only 10 days ago: still not.
    await repo.markPausedWarned(old.id, new Date(now - 10 * day));
    expect(await repo.findPausedToPurge(...purgeArgs)).not.toContain(old.id);

    // Warned 31 days ago: due.
    await repo.markPausedWarned(old.id, new Date(now - 31 * day));
    expect(await repo.findPausedToPurge(...purgeArgs)).toContain(old.id);
    expect(await repo.findPausedToPurge(...purgeArgs)).not.toContain(fresh.id);
  });

  it('allowing again clears the pause notice', async () => {
    const me = await user();
    await call('PUT', 'consents', me.bearer, { version: CONSENT_VERSION, autoSuggest: false, diagnostics: false });
    await call('PUT', 'consents/core', me.bearer, { granted: false });
    await new PrismaAccountRepository(prisma).markPausedWarned(me.id, new Date());
    expect((await prisma.user.findUniqueOrThrow({ where: { id: me.id } })).pausedWarnedAt).not.toBeNull();
    await call('PUT', 'consents', me.bearer, { version: CONSENT_VERSION, autoSuggest: false, diagnostics: false });
    const after = await prisma.user.findUniqueOrThrow({ where: { id: me.id } });
    expect(after.pausedWarnedAt).toBeNull();
    expect(after.consentPausedAt).toBeNull();
  });
});
