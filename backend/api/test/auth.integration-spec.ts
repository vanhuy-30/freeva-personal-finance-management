import { Prisma } from '@prisma/client';
import { OAUTH_VERIFIER } from '../src/modules/auth/domain/oauth';
import { ProfileModule } from '../src/modules/profile/profile.module';
import { randomBytes } from 'node:crypto';
import { Test } from '@nestjs/testing';
import { ConfigModule } from '@nestjs/config';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { AuthModule } from '../src/modules/auth/auth.module';
import { AUTH_REPOSITORY } from '../src/modules/auth/domain/auth.repository';
import { AuthService, TERMS_VERSION } from '../src/modules/auth/auth.service';
import { AppleTokens } from '../src/modules/auth/infrastructure/apple-tokens';
import { AuthCrypto } from '../src/modules/auth/infrastructure/auth-crypto';
import { API_LINK_PAGES } from '../src/modules/auth/auth-link';
import { AuthMailWorker } from '../src/modules/auth/infrastructure/auth-mail.worker';
import { PrismaProfileRepository } from '../src/modules/profile/infrastructure/prisma-profile.repository';
import { PrismaAuthRepository } from '../src/modules/auth/infrastructure/prisma-auth.repository';
import { purgeAuditEvents } from './support/audit-purge';

const oauthVerify = jest.fn();
const sendMail = jest
  .fn()
  .mockImplementation(async (message: { to: string }) => ({
    accepted: [message.to],
    rejected: [],
  }));
jest.mock('nodemailer', () => ({
  createTransport: () => ({ sendMail, close: jest.fn() }),
}));

// Explicit opt-in, never use the developer's .env database.
const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error(
    'AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test',
  );
}
process.env.DATABASE_URL = databaseUrl;

describe('BE-P1-001 / BE-P1-002 HTTP + PostgreSQL', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let crypto: AuthCrypto;
  let repository: PrismaAuthRepository;
  let auth: AuthService;
  let worker: AuthMailWorker;
  let base: string;
  const password = 'correct horse battery staple 7';

  it('MOB-P1-001 email-step normalizes, limits, and exposes only routing', async () => {
    const email = 'entry@example.test';
    const fresh = await request('auth/email-step', {
      email: ' Entry@Example.test ',
    });
    expect(fresh.status).toBe(200);
    expect(fresh.headers.get('cache-control')).toBe('no-store');
    expect(fresh.body).toEqual({ nextStep: 'register' });
    await auth.register(email, password);
    const existing = await request('auth/email-step', { email });
    expect(existing.body).toEqual({ nextStep: 'login' });
    for (let attempt = 0; attempt < 3; attempt++) {
      expect((await request('auth/email-step', { email })).status).toBe(200);
    }
    const limited = await request('auth/email-step', { email });
    expect(limited.status).toBe(429);
    expect(Number(limited.headers.get('retry-after'))).toBeGreaterThan(0);
    expect(
      (await request('auth/email-step', { email: 'invalid' })).status,
    ).toBe(400);
  });

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({
          ignoreEnvFile: true,
          isGlobal: true,
          load: [
            () => ({
              AUTH_SECRET_KEY: randomBytes(32).toString('hex'),
              NODE_ENV: 'test',
              MAIL_PROVIDER: 'smtp',
              SMTP_HOST: 'localhost',
              SMTP_FROM: 'noreply@example.test',
              SMTP_PORT: '1025',
            }),
          ],
        }),
        PrismaModule,
        AuthModule,
        ProfileModule,
      ],
    })
      .overrideProvider(OAUTH_VERIFIER)
      .useValue({ assertEnabled: jest.fn(), verify: oauthVerify })
      .compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api', { exclude: API_LINK_PAGES });
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
      }),
    );
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    crypto = app.get(AuthCrypto);
    auth = app.get(AuthService);
    worker = app.get(AuthMailWorker);
    repository = new PrismaAuthRepository(prisma);
    // Delivery is explicitly driven by tests to make lease/retry assertions deterministic.
    await worker.onModuleDestroy();
  });

  afterAll(async () => {
    await app?.close();
  });
  beforeEach(async () => {
    oauthVerify.mockReset();
    await prisma.oAuthChallenge.deleteMany();
    await purgeAuditEvents(prisma);
    await prisma.authRateLimit.deleteMany();
    await prisma.authMailJob.deleteMany();
    await prisma.authToken.deleteMany();
    await prisma.authSession.deleteMany();
    await prisma.user.deleteMany();
    sendMail.mockClear();
  });

  async function request(
    path: string,
    body?: object,
    bearer?: string,
    method = 'POST',
  ) {
    // Sign-up needs the terms box ticked; pass `termsAccepted: undefined` to leave it out.
    if (path === 'auth/register' && body && !('termsAccepted' in body)) {
      body = { ...body, termsAccepted: true };
    }
    const response = await fetch(`${base}/api/v1/${path}`, {
      method,
      headers: {
        ...(body ? { 'Content-Type': 'application/json' } : {}),
        ...(bearer ? { Authorization: `Bearer ${bearer}` } : {}),
      },
      body: body ? JSON.stringify(body) : undefined,
    });
    const text = await response.text();
    return {
      status: response.status,
      body: text ? JSON.parse(text) : undefined,
      headers: response.headers,
    };
  }
  async function oauthChallenge(provider = 'google') {
    const result = await request('auth/oauth/challenges', { provider });
    expect(result.status).toBe(200);
    expect(result.headers.get('cache-control')).toBe('no-store');
    expect(result.body.nonce).toBe(crypto.digest(result.body.challengeToken));
    return result.body.challengeToken as string;
  }

  it.each(['google', 'apple'] as const)(
    'BE-P1-003 %s creates identity and revocable session, rejects replay',
    async (provider) => {
      oauthVerify.mockResolvedValue({
        provider,
        subject: 'subject',
        email: 'oauth@example.test',
      });
      const challengeToken = await oauthChallenge(provider);
      const body = {
        provider,
        idToken: 'signed-token-fixture',
        challengeToken,
        termsAccepted: true,
      };
      const results = await Promise.all([
        request('auth/oauth/login', body),
        request('auth/oauth/login', body),
      ]);
      expect(results.map((r) => r.status).sort()).toEqual([200, 401]);
      const login = results.find((r) => r.status === 200)!;
      expect(login.headers.get('cache-control')).toBe('no-store');
      expect(await prisma.oAuthIdentity.count()).toBe(1);
      const user = await prisma.user.findUniqueOrThrow({
        where: { email: 'oauth@example.test' },
      });
      expect(user.passwordHash).toBeNull();
      expect(user.emailVerifiedAt).not.toBeNull();
      expect(user.termsVersion).toBe(TERMS_VERSION);
      expect(login.body.created).toBe(true);
      expect(
        (await request('sessions', undefined, login.body.accessToken, 'GET'))
          .status,
      ).toBe(200);
      expect(
        (await request('auth/logout', undefined, login.body.accessToken))
          .status,
      ).toBe(204);
      expect(
        (await request('sessions', undefined, login.body.accessToken, 'GET'))
          .status,
      ).toBe(401);
      // Returning Apple users may have no email; stable subject remains authoritative.
      // Signing in again needs no terms flag and creates nothing.
      oauthVerify.mockResolvedValue({ provider, subject: 'subject' });
      const again = await request('auth/oauth/login', {
        provider,
        idToken: 'signed-token-fixture',
        challengeToken: await oauthChallenge(provider),
      });
      expect(again.status).toBe(200);
      expect(again.body.created).toBe(false);
      expect(await prisma.user.count()).toBe(1);
    },
  );

  it('DS-P2-004 register records when and to which version of the terms the person agreed', async () => {
    const before = Date.now();
    await auth.register('terms@example.test', password);
    const user = await prisma.user.findUniqueOrThrow({
      where: { email: 'terms@example.test' },
    });
    expect(user.termsVersion).toBe(TERMS_VERSION);
    expect(user.termsAcceptedAt!.getTime()).toBeGreaterThanOrEqual(before);
    const over = await request('auth/register', {
      email: 'no-terms@example.test',
      password,
      termsAccepted: undefined,
    });
    expect(over.status).toBe(400);
  });

  it('DS-P2-004 onboarding answers are stored per field and keep what was not sent', async () => {
    await auth.register('answers@example.test', password);
    const user = await prisma.user.findUniqueOrThrow({
      where: { email: 'answers@example.test' },
    });
    expect(user.onboardingGoals).toEqual([]);
    const repository = new PrismaProfileRepository(prisma);
    expect(await repository.saveOnboarding(user.id, { goals: ['save', 'budget'] })).toBe(true);
    expect(await repository.saveOnboarding(user.id, { declaredIncome: { minMinor: 10_000_000n, maxMinor: 20_000_000n } })).toBe(true);
    const saved = await prisma.user.findUniqueOrThrow({ where: { id: user.id } });
    expect(saved.onboardingGoals).toEqual(['save', 'budget']);
    expect([saved.declaredIncomeMinMinor, saved.declaredIncomeMaxMinor]).toEqual([10_000_000n, 20_000_000n]);
    expect((await repository.find(user.id))?.declaredIncome)
      .toEqual({ minMinor: '10000000', maxMinor: '20000000', midpointMinor: '15000000', currencyCode: 'VND' });
    expect(await repository.saveDeclaredIncome(user.id, { minMinor: 40_000_000n, maxMinor: null })).toBe(true);
    expect((await repository.find(user.id))?.declaredIncome)
      .toEqual({ minMinor: '40000000', maxMinor: null, midpointMinor: '50000000', currencyCode: 'VND' });
    expect(await repository.saveDeclaredIncome(user.id, null)).toBe(true);
    const cleared = await prisma.user.findUniqueOrThrow({ where: { id: user.id } });
    expect([cleared.declaredIncomeMinMinor, cleared.declaredIncomeMaxMinor, cleared.declaredIncomeCurrencyCode]).toEqual([null, null, null]);
    // BE-P6-002: the DB check rejects a band the API would refuse.
    for (const data of [{ declaredIncomeMinMinor: 0n, declaredIncomeMaxMinor: null }, { declaredIncomeMinMinor: 20n, declaredIncomeMaxMinor: 10n },
      { declaredIncomeMinMinor: -1n, declaredIncomeMaxMinor: 10n }, { declaredIncomeMinMinor: null, declaredIncomeMaxMinor: 10n }]) {
      await expect(prisma.user.update({ where: { id: user.id }, data })).rejects.toThrow();
    }
    expect(await repository.saveOnboarding('00000000-0000-4000-8000-000000000000', {})).toBe(false);
  });

  it('BE-P1-003 does not merge existing/legacy emails or create unverified identities', async () => {
    await auth.register('owner@example.test', password);
    const original = await prisma.user.findUniqueOrThrow({
      where: { email: 'owner@example.test' },
    });
    for (const [identity, status, code] of [
      [{ provider: 'google', subject: 'different', email: original.email }, 409, 'OAUTH_EMAIL_IN_USE'],
      [{ provider: 'apple', subject: 'unverified' }, 401, 'INVALID_CREDENTIALS'],
    ] as const) {
      oauthVerify.mockResolvedValue(identity);
      const result = await request('auth/oauth/login', {
        provider: identity.provider,
        idToken: 'fixture',
        challengeToken: await oauthChallenge(identity.provider),
        termsAccepted: true,
      });
      expect([result.status, result.body.error.code]).toEqual([status, code]);
    }
    expect(await prisma.oAuthIdentity.count()).toBe(0);
    expect(await prisma.authSession.count()).toBe(0);
    expect(
      await prisma.user.findUnique({ where: { id: original.id } }),
    ).toEqual(original);
  });

  it('MOB-P6-006 a new OAuth account needs the terms; the session keeps the device', async () => {
    oauthVerify.mockResolvedValue({ provider: 'apple', subject: 'new', email: 'apple@example.test' });
    const device = { id: '6f1d2a8e-6a0b-4c1e-9a55-2f7b1c3d4e5f', name: 'iPhone 17', platform: 'ios', osVersion: '26.1' };
    const refused = await request('auth/oauth/login', {
      provider: 'apple', idToken: 'fixture', challengeToken: await oauthChallenge('apple'), device,
    });
    expect([refused.status, refused.body.error.code]).toEqual([409, 'OAUTH_TERMS_REQUIRED']);
    expect(await prisma.user.count()).toBe(0);
    expect(await prisma.oAuthChallenge.count()).toBe(0);
    for (let i = 0; i < 2; i++) {
      const login = await request('auth/oauth/login', {
        provider: 'apple', idToken: 'fixture', challengeToken: await oauthChallenge('apple'), termsAccepted: true, device,
      });
      expect(login.status).toBe(200);
      expect(login.body.created).toBe(i === 0);
    }
    const sessions = await prisma.authSession.findMany();
    expect(sessions).toHaveLength(1);
    expect([sessions[0].deviceName, sessions[0].platform]).toEqual(['iPhone 17', 'ios']);
  });

  it('BE-P6-004 an Apple sign-in with its code keeps the refresh token encrypted', async () => {
    oauthVerify.mockResolvedValue({ provider: 'apple', subject: 'kept', email: 'kept@example.test', clientId: 'com.vanhuy.freeva' });
    const exchange = jest.spyOn(app.get(AppleTokens), 'exchange').mockResolvedValue('apple-refresh-secret');
    try {
      const login = await request('auth/oauth/login', {
        provider: 'apple', idToken: 'fixture', challengeToken: await oauthChallenge('apple'),
        termsAccepted: true, authorizationCode: 'one-time-code',
      });
      expect(login.status).toBe(200);
      expect(exchange).toHaveBeenCalledWith('com.vanhuy.freeva', 'one-time-code');
      const row = await prisma.oAuthIdentity.findFirstOrThrow({ where: { subject: 'kept' } });
      expect(row.clientId).toBe('com.vanhuy.freeva');
      expect(row.refreshTokenEncrypted).not.toContain('apple-refresh-secret');
      expect(app.get(AuthCrypto).decrypt(row.refreshTokenEncrypted!)).toBe('apple-refresh-secret');

      // Apple refusing the code does not stop the sign-in or drop the kept token.
      exchange.mockResolvedValueOnce(null);
      const again = await request('auth/oauth/login', {
        provider: 'apple', idToken: 'fixture', challengeToken: await oauthChallenge('apple'), authorizationCode: 'stale',
      });
      expect([again.status, again.body.created]).toEqual([200, false]);
      expect((await prisma.oAuthIdentity.findFirstOrThrow({ where: { subject: 'kept' } })).refreshTokenEncrypted).toBe(row.refreshTokenEncrypted);
    } finally {
      exchange.mockRestore();
    }
  });

  it('BE-P1-003 validates DTO, provider binding and expiry before verifier, rate limits challenge requests', async () => {
    expect(
      (await request('auth/oauth/challenges', { provider: 'unknown' })).status,
    ).toBe(400);
    expect(
      (
        await request('auth/oauth/login', {
          provider: 'google',
          idToken: 'private-token',
          challengeToken: 'bad',
        })
      ).status,
    ).toBe(400);
    const challengeToken = await oauthChallenge();
    expect(
      (
        await request('auth/oauth/login', {
          provider: 'apple',
          idToken: 'fixture',
          challengeToken,
        })
      ).status,
    ).toBe(401);
    await prisma.oAuthChallenge.updateMany({
      data: { expiresAt: new Date(0) },
    });
    expect(
      (
        await request('auth/oauth/login', {
          provider: 'google',
          idToken: 'fixture',
          challengeToken,
        })
      ).status,
    ).toBe(401);
    expect(oauthVerify).not.toHaveBeenCalled();
    for (let i = 0; i < 28; i++) await oauthChallenge();
    const limited = await request('auth/oauth/challenges', {
      provider: 'google',
    });
    expect(limited.status).toBe(429);
    expect(Number(limited.headers.get('retry-after'))).toBeGreaterThan(0);
  });

  it('BE-P1-003 concurrent first logins keep one identity and independent sessions', async () => {
    oauthVerify.mockResolvedValue({
      provider: 'google',
      subject: 'same-subject',
      email: 'race@example.test',
    });
    const challenges = await Promise.all([oauthChallenge(), oauthChallenge()]);
    const results = await Promise.all(
      challenges.map((challengeToken) =>
        request('auth/oauth/login', {
          provider: 'google',
          idToken: 'fixture',
          challengeToken,
          termsAccepted: true,
        }),
      ),
    );
    expect(results.map((r) => r.status)).toEqual([200, 200]);
    expect(await prisma.user.count()).toBe(1);
    expect(await prisma.oAuthIdentity.count()).toBe(1);
    expect(await prisma.authSession.count()).toBe(2);
    expect(await prisma.oAuthChallenge.count()).toBe(0);
  });

  async function emailToken(
    email: string,
    purpose: 'verify_email' | 'reset_password',
  ) {
    const user = await prisma.user.findUniqueOrThrow({ where: { email } });
    const job = await prisma.authMailJob.findUniqueOrThrow({
      where: { userId_purpose: { userId: user.id, purpose } },
    });
    return crypto.decrypt(job.encryptedToken);
  }
  async function verified(email = 'owner@example.test') {
    expect((await request('auth/register', { email, password })).status).toBe(
      202,
    );
    expect(
      (
        await request('auth/verify-email', {
          token: await emailToken(email, 'verify_email'),
        })
      ).status,
    ).toBe(204);
    const login = await request('auth/login', { email, password });
    expect(login.status).toBe(200);
    return login.body as { accessToken: string; sessionId: string };
  }

  it('MOB-P1-002 persists own profile, increments version, and rejects concurrent stale writes', async () => {
    const owner = await verified('profile-owner@example.test');
    const other = await verified('profile-other@example.test');
    await prisma.currency.upsert({ where: { code: 'USD' }, update: {},
      create: { code: 'USD', minorDigits: 2, name: 'US Dollar' } });
    const current = await request('profile', undefined, owner.accessToken, 'GET');
    expect(current.status).toBe(200);
    // The onboarding answers are read only on this endpoint, so they are not sent back.
    const { goals, declaredIncome, displayCurrencyCode, autoSuggestEnabled, avatarUpdatedAt, emailVerifiedAt, ...editable } = current.body;
    expect(emailVerifiedAt).not.toBeNull();
    expect(goals).toEqual([]);
    expect(declaredIncome).toBeNull();
    const changes = { ...editable, locale: 'en', defaultCurrencyCode: 'USD',
      timezone: 'America/New_York', fiscalMonthStartDay: 28 };
    const writes = await Promise.all([
      request('profile', changes, owner.accessToken, 'PUT'),
      request('profile', changes, owner.accessToken, 'PUT'),
    ]);
    expect(writes.map(r => r.status).sort()).toEqual([200, 409]);
    expect((await request('profile', undefined, owner.accessToken, 'GET')).body)
      .toEqual({ ...changes, goals, declaredIncome, displayCurrencyCode, autoSuggestEnabled, avatarUpdatedAt, emailVerifiedAt, version: current.body.version + 1 });
    expect((await request('profile', undefined, other.accessToken, 'GET')).body)
      .toMatchObject({ locale: 'vi', defaultCurrencyCode: 'VND', fiscalMonthStartDay: 1 });
    await request('auth/logout', undefined, owner.accessToken);
    expect((await request('profile', undefined, owner.accessToken, 'GET')).status).toBe(401);
    expect((await request('profile', { ...changes, version: current.body.version + 1 }, owner.accessToken, 'PUT')).status).toBe(401);
  });

  it('BE-P6-007 seeds 22 currencies in display order', async () => {
    const user = await verified('currency-options@example.test');
    const res = await request('profile/options', undefined, user.accessToken, 'GET');
    expect(res.status).toBe(200);
    expect(res.body.currencies.map((c: { code: string }) => c.code))
      .toEqual(['VND', 'USD', 'EUR', 'JPY', 'GBP', 'CNY', 'CHF', 'AUD', 'CAD', 'HKD', 'SGD',
        'INR', 'KRW', 'SEK', 'MXN', 'NZD', 'NOK', 'TWD', 'BRL', 'ZAR', 'PLN', 'THB']);
    expect(res.body.currencies.find((c: { code: string }) => c.code === 'TWD'))
      .toMatchObject({ minorDigits: 2, symbol: 'NT$', isDefault: false });
    expect(res.body.currencies.find((c: { code: string }) => c.code === 'CNY'))
      .toMatchObject({ minorDigits: 2, symbol: 'CN¥', isDefault: false });
    expect(res.body.currencies.find((c: { code: string }) => c.code === 'VND'))
      .toMatchObject({ minorDigits: 0, symbol: '₫', isDefault: true });
  });

  it('BE-P6-003 onboarding sets the account currency and the income currency', async () => {
    const user = await verified('onboarding-currency@example.test');
    const before = (await request('profile', undefined, user.accessToken, 'GET')).body;
    expect((await request('profile/onboarding', { currencyCode: 'USD' }, user.accessToken, 'PATCH')).status).toBe(204);
    let profile = (await request('profile', undefined, user.accessToken, 'GET')).body;
    expect(profile).toMatchObject({ defaultCurrencyCode: 'USD', version: before.version + 1, declaredIncome: null });
    // The same currency again (the income save always sends it) changes nothing, so no version bump.
    expect((await request('profile/onboarding', { currencyCode: 'USD' }, user.accessToken, 'PATCH')).status).toBe(204);
    expect((await request('profile', undefined, user.accessToken, 'GET')).body.version).toBe(before.version + 1);
    expect((await request('profile/onboarding', { currencyCode: 'EUR', declaredIncome: { minMinor: '100000', maxMinor: '250000' } },
      user.accessToken, 'PATCH')).status).toBe(204);
    profile = (await request('profile', undefined, user.accessToken, 'GET')).body;
    expect(profile.defaultCurrencyCode).toBe('EUR');
    expect(profile.declaredIncome).toEqual({ minMinor: '100000', maxMinor: '250000', midpointMinor: '175000', currencyCode: 'EUR' });
    // Without a code the band is in the stored account currency.
    expect((await request('profile/onboarding', { declaredIncome: { minMinor: '0', maxMinor: '100000' } }, user.accessToken, 'PATCH')).status).toBe(204);
    expect((await request('profile', undefined, user.accessToken, 'GET')).body.declaredIncome.currencyCode).toBe('EUR');
    for (const currencyCode of ['XXX', 'usd', 'US']) {
      expect((await request('profile/onboarding', { currencyCode }, user.accessToken, 'PATCH')).status).toBe(400);
    }
    expect((await request('profile', undefined, user.accessToken, 'GET')).body.defaultCurrencyCode).toBe('EUR');
  });

  it('BE-P6-003 Cá nhân income is stored in the current account currency', async () => {
    const user = await verified('income-sheet@example.test');
    expect((await request('profile/onboarding', { currencyCode: 'JPY' }, user.accessToken, 'PATCH')).status).toBe(204);
    expect((await request('profile/declared-income', { declaredIncome: { minMinor: '200000', maxMinor: '300000' } }, user.accessToken, 'PUT')).status).toBe(204);
    expect((await request('profile', undefined, user.accessToken, 'GET')).body.declaredIncome).toMatchObject({ currencyCode: 'JPY' });
    expect((await request('profile/declared-income', { declaredIncome: null }, user.accessToken, 'PUT')).status).toBe(204);
    const row = await prisma.user.findUniqueOrThrow({ where: { email: 'income-sheet@example.test' } });
    expect([row.declaredIncomeMinMinor, row.declaredIncomeCurrencyCode]).toEqual([null, null]);
  });

  // A change holding the user row while a save is under way: the save must see the row as it is once that commits.
  async function whileRowHeld(email: string, change: (tx: Prisma.TransactionClient, id: string) => Promise<unknown>,
    save: (id: string) => Promise<boolean>) {
    const { id } = await prisma.user.findUniqueOrThrow({ where: { email } });
    let pending!: Promise<boolean>;
    await prisma.$transaction(async (tx) => {
      await change(tx, id);
      pending = save(id);
      await new Promise((resolve) => setTimeout(resolve, 300));
    });
    return { id, saved: await pending };
  }

  it('BE-P6-003 a band saved while the currency changes is stored in the new currency', async () => {
    await auth.register('income-race@example.test', password);
    const repository = new PrismaProfileRepository(prisma);
    const toUsd = (tx: Prisma.TransactionClient, id: string) => tx.user.update({ where: { id }, data: { defaultCurrencyCode: 'USD' } });
    const band = { minMinor: 100_000n, maxMinor: 250_000n };
    let held = await whileRowHeld('income-race@example.test', toUsd, (id) => repository.saveDeclaredIncome(id, band));
    expect(held.saved).toBe(true);
    expect((await prisma.user.findUniqueOrThrow({ where: { id: held.id } })).declaredIncomeCurrencyCode).toBe('USD');
    const toJpy = (tx: Prisma.TransactionClient, id: string) => tx.user.update({ where: { id }, data: { defaultCurrencyCode: 'JPY' } });
    held = await whileRowHeld('income-race@example.test', toJpy, (id) => repository.saveOnboarding(id, { declaredIncome: band }));
    expect((await prisma.user.findUniqueOrThrow({ where: { id: held.id } })).declaredIncomeCurrencyCode).toBe('JPY');
  });

  it('BE-P6-003 a save for an account deleted meanwhile reports it gone, not an error', async () => {
    const repository = new PrismaProfileRepository(prisma);
    const remove = (tx: Prisma.TransactionClient, id: string) => tx.user.delete({ where: { id } });
    const band = { minMinor: 100_000n, maxMinor: 250_000n };
    await auth.register('gone-1@example.test', password);
    expect((await whileRowHeld('gone-1@example.test', remove, (id) => repository.saveDeclaredIncome(id, band))).saved).toBe(false);
    await auth.register('gone-2@example.test', password);
    expect((await whileRowHeld('gone-2@example.test', remove,
      (id) => repository.saveOnboarding(id, { currencyCode: 'USD', declaredIncome: band }))).saved).toBe(false);
  });

  it('BE-P6-003 declared income and its currency are both set or both null', async () => {
    await auth.register('income-currency@example.test', password);
    const { id } = await prisma.user.findUniqueOrThrow({ where: { email: 'income-currency@example.test' } });
    for (const data of [
      { declaredIncomeMinMinor: 10n, declaredIncomeMaxMinor: 20n, declaredIncomeCurrencyCode: null },
      { declaredIncomeMinMinor: null, declaredIncomeMaxMinor: null, declaredIncomeCurrencyCode: 'VND' },
    ]) {
      await expect(prisma.user.update({ where: { id }, data })).rejects.toThrow();
    }
    await prisma.user.update({ where: { id }, data: { declaredIncomeMinMinor: 10n, declaredIncomeMaxMinor: 20n, declaredIncomeCurrencyCode: 'USD' } });
  });

  it('normalizes email, hashes passwords/tokens, verifies once, lists and logs out', async () => {
    expect(
      (
        await request('auth/register', {
          email: ' Owner@Example.Test ',
          password,
        })
      ).status,
    ).toBe(202);
    const user = await prisma.user.findUniqueOrThrow({
      where: { email: 'owner@example.test' },
    });
    expect(user.passwordHash).toMatch(/^\$argon2id\$/);
    expect(user.defaultCurrencyCode).toBe('VND');
    const unverifiedLogin = await request('auth/login', {
      email: user.email,
      password,
    });
    expect(unverifiedLogin.status).toBe(200);
    expect(
      (
        await request(
          'sessions',
          undefined,
          unverifiedLogin.body.accessToken,
          'GET',
        )
      ).status,
    ).toBe(200);
    expect(
      (await prisma.user.findUniqueOrThrow({ where: { id: user.id } }))
        .emailVerifiedAt,
    ).toBeNull();
    expect(
      (
        await request('auth/login', {
          email: user.email,
          password: 'incorrect password',
        })
      ).status,
    ).toBe(401);
    expect(
      (
        await request(
          'auth/logout',
          undefined,
          unverifiedLogin.body.accessToken,
        )
      ).status,
    ).toBe(204);
    const token = await emailToken(user.email, 'verify_email');
    expect((await prisma.authToken.findFirstOrThrow()).tokenHash).not.toBe(
      token,
    );
    await worker.flush();
    expect(sendMail).toHaveBeenCalledWith(
      expect.objectContaining({
        to: user.email,
        text: expect.stringContaining(token),
      }),
    );
    expect(await prisma.authMailJob.count()).toBe(0);
    expect((await request('auth/verify-email', { token })).status).toBe(204);
    expect((await request('auth/verify-email', { token })).status).toBe(400);
    const login = await request('auth/login', { email: user.email, password });
    expect(login.status).toBe(200);
    expect(login.headers.get('cache-control')).toBe('no-store');
    expect((await prisma.authSession.findFirstOrThrow()).tokenHash).not.toBe(
      login.body.accessToken,
    );
    const list = await request(
      'sessions',
      undefined,
      login.body.accessToken,
      'GET',
    );
    expect(list.body.sessions).toEqual([
      expect.objectContaining({ id: login.body.sessionId, current: true }),
    ]);
    expect(list.body.sessions[0]).not.toHaveProperty('tokenHash');
    expect(
      (await request('auth/logout', undefined, login.body.accessToken)).status,
    ).toBe(204);
    expect(
      (await request('sessions', undefined, login.body.accessToken, 'GET'))
        .status,
    ).toBe(401);
  });

  it('does not overwrite duplicate registration and says the email is taken', async () => {
    const body = { email: 'owner@example.test', password };
    await request('auth/register', body);
    const before = await prisma.user.findUniqueOrThrow({
      where: { email: body.email },
    });
    const again = await request('auth/register', {
      ...body,
      password: 'different password value 2',
    });
    expect(again.status).toBe(409);
    expect(again.body).toEqual({
      error: {
        code: 'EMAIL_TAKEN',
        message: 'This email already has an account',
      },
    });
    expect(
      (await prisma.user.findUniqueOrThrow({ where: { email: body.email } }))
        .passwordHash,
    ).toBe(before.passwordHash);
    expect(
      (await request('auth/password-resets', { email: 'missing@example.test' }))
        .body,
    ).toEqual(
      (await request('auth/password-resets', { email: body.email })).body,
    );
    const missing = await request('auth/login', {
      email: 'missing@example.test',
      password,
    });
    expect(missing.status).toBe(401);
    expect(
      (
        await request('auth/login', {
          ...body,
          password: 'wrong password value',
        })
      ).body,
    ).toEqual(missing.body);
  });

  it('enforces session ownership, per-session and all-session revoke, and expiry', async () => {
    const owner = await verified();
    const other = await verified('other@example.test');
    expect(
      (
        await request(
          `sessions/${other.sessionId}`,
          undefined,
          owner.accessToken,
          'DELETE',
        )
      ).status,
    ).toBe(204);
    expect(
      (await request('sessions', undefined, other.accessToken, 'GET')).status,
    ).toBe(200);
    const second = (
      await request('auth/login', { email: 'owner@example.test', password })
    ).body;
    expect(
      (
        await request(
          `sessions/${owner.sessionId}`,
          undefined,
          second.accessToken,
          'DELETE',
        )
      ).status,
    ).toBe(204);
    expect(
      (await request('sessions', undefined, owner.accessToken, 'GET')).status,
    ).toBe(401);
    expect(
      (await request('sessions', undefined, second.accessToken, 'DELETE'))
        .status,
    ).toBe(204);
    expect(
      (await request('sessions', undefined, second.accessToken, 'GET')).status,
    ).toBe(401);
    await prisma.authSession.update({
      where: { id: other.sessionId },
      data: { expiresAt: new Date(0) },
    });
    expect(
      (await request('sessions', undefined, other.accessToken, 'GET')).status,
    ).toBe(401);
  });

  it('BE-P6-001 keeps one session per device and lists device details', async () => {
    const email = 'owner@example.test';
    const first = await verified(email);
    const phone = {
      id: '5b0f3c1e-8d7a-4c2b-9e6f-1a2b3c4d5e6f',
      name: ' iPhone 15 Pro ',
      platform: 'ios',
      osVersion: '18.1',
    };
    const before = (
      await request('auth/login', { email, password, device: phone })
    ).body;
    const again = await request('auth/login', {
      email,
      password,
      device: { ...phone, osVersion: '18.2' },
    });
    expect(again.status).toBe(200);
    // The same phone signing in again ends its previous session only.
    expect(
      (await request('sessions', undefined, before.accessToken, 'GET')).status,
    ).toBe(401);
    const list = await request(
      'sessions',
      undefined,
      again.body.accessToken,
      'GET',
    );
    expect(list.status).toBe(200);
    expect(list.body.sessions).toHaveLength(2);
    const mine = list.body.sessions.find(
      (s: { current: boolean }) => s.current,
    );
    expect(mine).toMatchObject({
      id: again.body.sessionId,
      deviceName: 'iPhone 15 Pro',
      platform: 'ios',
      osVersion: '18.2',
    });
    expect(typeof mine.lastUsedAt).toBe('string');
    const legacy = list.body.sessions.find(
      (s: { id: string }) => s.id === first.sessionId,
    );
    expect(legacy).toMatchObject({
      deviceName: null,
      platform: null,
      osVersion: null,
    });

    // Use moves lastUsedAt, at most once an hour.
    const old = new Date(Date.now() - 2 * 60 * 60_000);
    await prisma.authSession.update({
      where: { id: first.sessionId },
      data: { lastUsedAt: old },
    });
    await request('sessions', undefined, first.accessToken, 'GET');
    const touched = await prisma.authSession.findUniqueOrThrow({
      where: { id: first.sessionId },
    });
    expect(touched.lastUsedAt.getTime()).toBeGreaterThan(old.getTime());

    for (const device of [
      { ...phone, id: 'not-a-uuid' },
      { ...phone, platform: 'web' },
      { ...phone, name: 'x'.repeat(81) },
      { ...phone, extra: true },
    ]) {
      await prisma.authRateLimit.deleteMany();
      expect(
        (await request('auth/login', { email, password, device })).status,
      ).toBe(400);
    }
  });

  it('DS-P2-003 changes the password while signed in, keeps this session and ends the others', async () => {
    const email = 'owner@example.test';
    const first = await verified();
    const second = (await request('auth/login', { email, password }))
      .body as { accessToken: string };
    const next = 'another secure password 9';
    const change = (current: string, fresh: string, bearer = first.accessToken) =>
      request(
        'auth/change-password',
        { currentPassword: current, newPassword: fresh },
        bearer,
      );
    expect((await change('wrong password entirely 1', next)).status).toBe(403);
    expect((await change(password, 'no digits in this one')).status).toBe(400);
    expect((await change(password, password)).status).toBe(400);
    expect(
      (await request('auth/change-password', { currentPassword: password, newPassword: next })).status,
    ).toBe(401);
    expect((await change(password, next)).status).toBe(204);
    expect(
      (await request('sessions', undefined, first.accessToken, 'GET')).status,
    ).toBe(200);
    expect(
      (await request('sessions', undefined, second.accessToken, 'GET')).status,
    ).toBe(401);
    expect((await request('auth/login', { email, password })).status).toBe(401);
    expect(
      (await request('auth/login', { email, password: next })).status,
    ).toBe(200);
    expect(
      await prisma.auditEvent.count({
        where: { action: 'auth.change_password', outcome: 'success' },
      }),
    ).toBe(1);
    const tries = [];
    for (let i = 0; i < 6; i++) {
      tries.push((await change('wrong password entirely 1', password)).status);
    }
    expect(tries).toContain(429);
  });

  it('atomically consumes reset once, changes password, revokes sessions and invalidates other tokens', async () => {
    const login = await verified();
    await request('auth/password-resets', { email: 'owner@example.test' });
    const token = await emailToken('owner@example.test', 'reset_password');
    expect((await request('auth/verify-email', { token })).status).toBe(400);
    const newPassword = 'brand new secure password 5';
    const responses = await Promise.all(
      [1, 2].map(() =>
        request('auth/reset-password', { token, password: newPassword }),
      ),
    );
    expect(responses.map((r) => r.status).sort()).toEqual([204, 400]);
    expect(
      (await request('sessions', undefined, login.accessToken, 'GET')).status,
    ).toBe(401);
    expect(
      (await request('auth/login', { email: 'owner@example.test', password }))
        .status,
    ).toBe(401);
    expect(
      (
        await request('auth/login', {
          email: 'owner@example.test',
          password: newPassword,
        })
      ).status,
    ).toBe(200);
    expect(await prisma.authToken.count()).toBe(0);
    expect(
      await prisma.auditEvent.count({
        where: { action: 'auth.reset_password', outcome: 'success' },
      }),
    ).toBe(1);
  });

  it('MOB-P2-017 profile shows when the email was confirmed', async () => {
    const email = 'flag@example.test';
    await request('auth/register', { email, password });
    const login = await request('auth/login', { email, password });
    expect(login.status).toBe(200);
    const before = await request('profile', undefined, login.body.accessToken, 'GET');
    expect(before.status).toBe(200);
    expect(before.body.emailVerifiedAt).toBeNull();
    const token = await emailToken(email, 'verify_email');
    expect((await request('auth/verify-email', { token })).status).toBe(204);
    const after = await request('profile', undefined, login.body.accessToken, 'GET');
    expect(Date.parse(after.body.emailVerifiedAt)).toBeGreaterThan(Date.now() - 60_000);
    // Asking for another email once confirmed changes nothing, and the flag stays.
    expect((await request('auth/email-verifications', { email })).status).toBe(202);
    expect((await request('profile', undefined, login.body.accessToken, 'GET')).body.emailVerifiedAt).toBe(after.body.emailVerifiedAt);
  });

  it('MOB-P6-023 writes auth emails in the account language', async () => {
    const subjects = async () => {
      await worker.flush();
      return (sendMail.mock.calls.at(-1)?.[0] as { subject: string }).subject;
    };
    await request('auth/register', { email: 'owner@example.test', password, locale: 'en' });
    expect(await subjects()).toBe('Freeva — Verify your email');
    await auth.requestEmail('owner@example.test', 'reset_password');
    expect(await subjects()).toBe('Freeva — Reset your password');
  });

  it('emails a link whose fragment token works, and opening the landing page never consumes it', async () => {
    const email = 'owner@example.test';
    const linkToken = async (purpose: 'verify' | 'reset') => {
      await worker.flush();
      const message = sendMail.mock.calls.at(-1)?.[0] as { text: string };
      const url = new URL(/https?:\/\/\S+/.exec(message.text)![0]);
      expect(url.pathname).toBe(purpose === 'verify' ? '/verify-email' : '/reset-password');
      expect(url.search).toBe('');
      const token = new URLSearchParams(url.hash.slice(1)).get('token')!;
      expect(token).toMatch(/^[a-f0-9]{64}$/);
      expect(message.text.split(token)).toHaveLength(2);
      return { token, path: url.pathname };
    };

    await request('auth/register', { email, password });
    const verify = await linkToken('verify');
    for (const method of ['GET', 'HEAD']) {
      const page = await fetch(`${base}${verify.path}`, { method });
      expect(page.status).toBe(200);
    }
    expect((await request('auth/verify-email', { token: verify.token })).status).toBe(204);
    expect((await request('auth/verify-email', { token: verify.token })).status).toBe(400);

    await request('auth/password-resets', { email });
    const reset = await linkToken('reset');
    expect((await fetch(`${base}${reset.path}`)).status).toBe(200);
    const newPassword = 'brand new secure password 5';
    expect((await request('auth/reset-password', { token: reset.token, password: newPassword })).status).toBe(204);
    expect((await request('auth/reset-password', { token: reset.token, password: newPassword })).status).toBe(400);
    expect((await request('auth/login', { email, password: newPassword })).status).toBe(200);
  });

  it('MOB-P2-021 checks a reset token without spending it', async () => {
    const email = 'check@example.test';
    await verified(email);
    await request('auth/password-resets', { email });
    const token = await emailToken(email, 'reset_password');
    const tokens = () => prisma.authToken.count({ where: { purpose: 'reset_password' } });
    expect(await tokens()).toBe(1);
    // Asking any number of times changes nothing and the token still works.
    for (let i = 0; i < 3; i++) {
      expect((await request('auth/reset-password/check', { token })).status).toBe(204);
    }
    expect(await tokens()).toBe(1);
    // A verification token is not a reset token.
    expect((await request('auth/reset-password/check', { token: await emailToken(email, 'verify_email').catch(() => 'f'.repeat(64)) })).status).toBe(400);
    // A newer email replaces the older link.
    await request('auth/password-resets', { email });
    expect((await request('auth/reset-password/check', { token })).status).toBe(400);
    const current = await emailToken(email, 'reset_password');
    expect((await request('auth/reset-password/check', { token: current })).status).toBe(204);
    // Expired.
    await prisma.authToken.updateMany({ data: { expiresAt: new Date(Date.now() - 1000) } });
    const expired = await request('auth/reset-password/check', { token: current });
    expect(expired.status).toBe(400);
    expect(expired.body.error.code).toBe('INVALID_TOKEN');
    // Malformed or missing tokens are plain validation errors.
    for (const body of [{ token: 'abc' }, { token: 'g'.repeat(64) }, {}, { token: current, extra: 1 }]) {
      expect((await request('auth/reset-password/check', body)).status).toBe(400);
    }
  });

  it('MOB-P2-021 a used reset token no longer passes the check', async () => {
    const email = 'used@example.test';
    await verified(email);
    await request('auth/password-resets', { email });
    const token = await emailToken(email, 'reset_password');
    expect((await request('auth/reset-password/check', { token })).status).toBe(204);
    expect((await request('auth/reset-password', { token, password: 'brand new secure password 5' })).status).toBe(204);
    expect((await request('auth/reset-password/check', { token })).status).toBe(400);
  });

  it('rejects expired/replaced tokens; reset does not verify unverified accounts', async () => {
    const email = 'owner@example.test';
    await request('auth/register', { email, password });
    const old = await emailToken(email, 'verify_email');
    await request('auth/email-verifications', { email });
    expect((await request('auth/verify-email', { token: old })).status).toBe(
      400,
    );
    const current = await emailToken(email, 'verify_email');
    await prisma.authToken.updateMany({ data: { expiresAt: new Date(0) } });
    expect(
      (await request('auth/verify-email', { token: current })).status,
    ).toBe(400);
    await request('auth/password-resets', { email });
    expect(
      (
        await request('auth/reset-password', {
          token: await emailToken(email, 'reset_password'),
          password,
        })
      ).status,
    ).toBe(204);
    expect((await request('auth/login', { email, password })).status).toBe(200);
    expect(
      (await prisma.user.findUniqueOrThrow({ where: { email } }))
        .emailVerifiedAt,
    ).toBeNull();
    await request('auth/email-verifications', { email });
    expect(
      (
        await request('auth/verify-email', {
          token: await emailToken(email, 'verify_email'),
        })
      ).status,
    ).toBe(204);
  });

  it('prevents sessions from an old password after a concurrent reset', async () => {
    await verified();
    const user = await prisma.user.findUniqueOrThrow({
      where: { email: 'owner@example.test' },
    });
    await auth.requestEmail(user.email, 'reset_password');
    const token = await emailToken(user.email, 'reset_password');
    const newHash = await crypto.hashPassword('changed strong password');
    const hash = crypto.digest(crypto.token());
    await Promise.all([
      repository.createSession(
        user.id,
        user.passwordHash!,
        hash,
        new Date(Date.now() + 60_000),
      ),
      repository.consumeChallenge(
        crypto.digest(token),
        'reset_password',
        newHash,
      ),
    ]);
    expect(await repository.findSession(hash)).toBeNull();
    expect(
      await repository.createSession(
        user.id,
        user.passwordHash!,
        crypto.digest(crypto.token()),
        new Date(Date.now() + 60_000),
      ),
    ).toBeNull();
  });

  it('limits normalized email attempts, returns Retry-After and fails closed on storage errors', async () => {
    for (let i = 0; i < 5; i++)
      expect(
        (
          await request('auth/login', {
            email: ' Owner@Example.Test ',
            password,
          })
        ).status,
      ).toBe(401);
    const limited = await request('auth/login', {
      email: 'owner@example.test',
      password,
    });
    expect(limited.status).toBe(429);
    expect(Number(limited.headers.get('retry-after'))).toBeGreaterThan(0);
    expect(JSON.stringify(await prisma.authRateLimit.findMany())).not.toContain(
      'owner',
    );
    await prisma.authRateLimit.updateMany({ data: { expiresAt: new Date(0) } });
    expect(
      (await request('auth/login', { email: 'owner@example.test', password }))
        .status,
    ).toBe(401);
    const db = app.get<PrismaAuthRepository>(AUTH_REPOSITORY);
    const spy = jest
      .spyOn(db, 'takeRateLimit')
      .mockRejectedValueOnce(new Error('sensitive database detail'));
    expect(
      (await request('auth/login', { email: 'owner@example.test', password }))
        .body,
    ).toEqual({
      error: {
        code: 'AUTH_UNAVAILABLE',
        message: 'Authentication is temporarily unavailable',
      },
    });
    spy.mockRestore();
  });

  it('enforces atomic shared counters under concurrency and IP limit across emails', async () => {
    const secondRepository = new PrismaAuthRepository(prisma);
    const results = await Promise.all(
      Array.from({ length: 20 }, (_, i) =>
        (i % 2 ? repository : secondRepository).takeRateLimit(
          'a'.repeat(64),
          5,
          900,
        ),
      ),
    );
    expect(results.filter((n) => n === 0)).toHaveLength(5);
    for (let i = 0; i < 30; i++)
      expect(
        (
          await request('auth/password-resets', {
            email: `user${i}@example.test`,
          })
        ).status,
      ).toBe(202);
    expect(
      (await request('auth/password-resets', { email: 'new@example.test' }))
        .status,
    ).toBe(429);
  });

  it('retries mail failures without exposing token, and guards replacement from an old worker', async () => {
    await request('auth/register', { email: 'owner@example.test', password });
    sendMail.mockRejectedValueOnce(new Error('SMTP failed'));
    await worker.flush();
    expect(await prisma.authMailJob.count()).toBe(1);
    expect(await repository.claimMail()).toBeNull();
    await prisma.authMailJob.updateMany({ data: { availableAt: new Date(0) } });
    const old = await repository.claimMail();
    await auth.requestEmail('owner@example.test', 'verify_email');
    await repository.completeMail(old!.id);
    expect(await prisma.authMailJob.count()).toBe(1);
    await worker.flush();
    expect(await prisma.authMailJob.count()).toBe(0);
  });

  it('rolls back reset, login and revoke when audit storage fails', async () => {
    const login = await verified();
    const email = 'owner@example.test';
    await auth.requestEmail(email, 'reset_password');
    const token = await emailToken(email, 'reset_password');
    const before = await prisma.user.findUniqueOrThrow({ where: { email } });
    await prisma.$executeRaw`CREATE FUNCTION auth_test_reject_audit() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'Test audit outage'; END $$`;
    await prisma.$executeRaw`CREATE TRIGGER auth_test_audit_failure BEFORE INSERT ON "AuditEvent" FOR EACH ROW EXECUTE FUNCTION auth_test_reject_audit()`;
    try {
      oauthVerify.mockResolvedValue({
        provider: 'google',
        subject: 'rollback',
        email: 'rollback@example.test',
      });
      const challengeToken = await oauthChallenge();
      expect(
        (
          await request('auth/oauth/login', {
            provider: 'google',
            idToken: 'fixture',
            challengeToken,
            termsAccepted: true,
          })
        ).status,
      ).toBe(503);
      expect(await prisma.oAuthIdentity.count()).toBe(0);
      expect(
        await prisma.user.findUnique({
          where: { email: 'rollback@example.test' },
        }),
      ).toBeNull();
      expect(await prisma.oAuthChallenge.count()).toBe(1);
      expect(
        (
          await request('auth/reset-password', {
            token,
            password: 'changed test password 9',
          })
        ).status,
      ).toBe(503);
      expect(
        (await prisma.user.findUniqueOrThrow({ where: { email } }))
          .passwordHash,
      ).toBe(before.passwordHash);
      expect(
        (await request('sessions', undefined, login.accessToken, 'DELETE'))
          .status,
      ).toBe(503);
      expect(
        (await request('sessions', undefined, login.accessToken, 'GET')).status,
      ).toBe(200);
      expect((await request('auth/login', { email, password })).status).toBe(
        503,
      );
      expect(await prisma.authSession.count()).toBe(1);
    } finally {
      await prisma.$executeRaw`DROP TRIGGER auth_test_audit_failure ON "AuditEvent"`;
      await prisma.$executeRaw`DROP FUNCTION auth_test_reject_audit()`;
    }
    expect(
      (
        await request('auth/reset-password', {
          token,
          password: 'changed test password 9',
        })
      ).status,
    ).toBe(204);
  });

  it('handles concurrent registration and verification without duplicate identities or token reuse', async () => {
    const email = 'owner@example.test';
    const registrations = await Promise.all(
      [1, 2].map(() => request('auth/register', { email, password })),
    );
    expect(registrations.map((response) => response.status).sort()).toEqual([
      202, 409,
    ]);
    expect(await prisma.user.count()).toBe(1);
    expect(await prisma.authMailJob.count()).toBe(1);
    const token = await emailToken(email, 'verify_email');
    const verification = await Promise.all(
      [1, 2].map(() => request('auth/verify-email', { token })),
    );
    expect(verification.map((response) => response.status).sort()).toEqual([
      204, 400,
    ]);
  });

  it('validates bodies and credentials without reflecting secrets', async () => {
    const response = await request('auth/register', {
      email: 'bad email',
      password: 'secret',
      role: 'staff',
    });
    expect(response.status).toBe(400);
    expect(response.body).toEqual({
      error: {
        code: 'VALIDATION_ERROR',
        message: 'Invalid request',
        details: [],
      },
    });
    expect(
      (
        await request('auth/register', {
          email: 'valid@example.test',
          password: 'a'.repeat(129),
        })
      ).status,
    ).toBe(400);
    // DS-P2-004: a new password needs a letter and a digit; symbols optional.
    for (const weak of ['no digits in this one', '1234567890123']) {
      expect(
        (await request('auth/register', { email: 'valid@example.test', password: weak }))
          .status,
      ).toBe(400);
    }
    expect(
      (
        await request('auth/register', {
          email: 'rule@example.test',
          password: 'mật khẩu có số 7',
        })
      ).status,
    ).toBe(202);
    expect(
      (await request('sessions', undefined, undefined, 'GET')).status,
    ).toBe(401);
    expect(
      (await request('sessions', undefined, 'staff-credential', 'GET')).status,
    ).toBe(401);
    const login = await verified();
    expect(
      (
        await request(
          'sessions/not-a-uuid',
          undefined,
          login.accessToken,
          'DELETE',
        )
      ).status,
    ).toBe(400);
  });
});
