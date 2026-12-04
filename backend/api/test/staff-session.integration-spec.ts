import { randomBytes, randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { configureHttp } from '../src/core/http/configure-http';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { AuthMailWorker } from '../src/modules/auth/infrastructure/auth-mail.worker';
import { StaffSessionModule } from '../src/modules/staff-auth/staff-session.module';
import { purgeAuditEvents } from './support/audit-purge';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

describe('WA-P2-105 staff sign-in audit HTTP + PostgreSQL', () => {
  const staffToken = randomBytes(32).toString('hex');
  const staffActorId = randomUUID();
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          AUTH_SECRET_KEY: randomBytes(32).toString('hex'), NODE_ENV: 'test', MAIL_PROVIDER: 'smtp',
          SMTP_HOST: 'localhost', SMTP_PORT: '1025', MAIL_FROM: 'noreply@example.test',
          STAFF_AUTH_TOKEN: staffToken, STAFF_ACTOR_ID: staffActorId,
        })] }),
        PrismaModule, StaffSessionModule,
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    configureHttp(app);
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    await app.get(AuthMailWorker).onModuleDestroy();
  });

  const clean = async () => {
    await prisma.authRateLimit.deleteMany();
    await purgeAuditEvents(prisma, { action: 'staff.sign_in' });
  };
  beforeEach(clean);
  afterAll(async () => {
    if (prisma) await clean();
    await app?.close();
  });

  const signIn = (token?: string) =>
    fetch(`${base}/api/admin/sessions`, { method: 'POST', headers: token ? { Authorization: `Bearer ${token}` } : {} });

  it('audits a right token as success and a wrong one as failure, without storing the token', async () => {
    const ok = await signIn(staffToken);
    expect(ok.status).toBe(204);
    expect(ok.headers.get('cache-control')).toBe('no-store');
    const wrong = await signIn('x'.repeat(64));
    expect(wrong.status).toBe(401);
    expect(await wrong.json()).toMatchObject({ error: { code: 'STAFF_AUTH_INVALID' } });
    expect((await signIn()).status).toBe(401);
    const events = await prisma.auditEvent.findMany({ where: { action: 'staff.sign_in' }, orderBy: { occurredAt: 'asc' } });
    expect(events.map((e) => [e.outcome, e.actorType, e.actorId])).toEqual([
      ['success', 'staff', staffActorId],
      ['failure', 'system', null],
      ['failure', 'system', null],
    ]);
    expect(JSON.stringify(events)).not.toContain(staffToken);
  });

  it('stops guessing after 30 attempts from one address', async () => {
    for (let i = 0; i < 30; i += 1) expect((await signIn('y'.repeat(64))).status).toBe(401);
    const limited = await signIn(staffToken);
    expect(limited.status).toBe(429);
    expect(limited.headers.get('retry-after')).toBeTruthy();
    expect(await prisma.auditEvent.count({ where: { action: 'staff.sign_in', outcome: 'success' } })).toBe(0);
  });
});
