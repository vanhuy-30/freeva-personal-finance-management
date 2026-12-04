import { randomBytes, randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { configureHttp } from '../src/core/http/configure-http';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { AdminFeedbackModule } from '../src/modules/admin-feedback/admin-feedback.module';
import { purgeAuditEvents } from './support/audit-purge';
import { removeStaff, seedStaffSession } from './support/staff-session';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

type Item = { id: string; kind: string; topic: string; message: string; handledAt: string | null; replyEmail?: string | null };
type Page = { total: number; counts: Record<string, number>; items: Item[] };

describe('WA-P7-E01 admin Góp ý (HTTP + PostgreSQL)', () => {
  const staffToken = randomBytes(32).toString('hex');
  const staffActorId = randomUUID();
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;
  let userId: string;
  let email: string;
  let ids: { bug: string; idea: string; praise: string };

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          NODE_ENV: 'test',
        })] }),
        PrismaModule, AdminFeedbackModule,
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

  beforeEach(async () => {
    await prisma.feedback.deleteMany();
    userId = randomUUID();
    email = `feedback-${userId}@example.test`;
    await prisma.user.create({ data: { id: userId, email, defaultCurrencyCode: 'VND' } });
    const add = (kind: string, topic: string, allowReply: boolean, minutesAgo: number) =>
      prisma.feedback.create({
        data: { userId, kind, topic, message: `${kind} message`, allowReply, appVersion: '1.0.0+12', createdAt: new Date(Date.now() - minutesAgo * 60_000) },
      });
    const [bug, idea, praise] = await Promise.all([
      add('bug', 'record', true, 3),
      add('idea', 'reports', false, 2),
      add('praise', 'record', false, 1),
    ]);
    ids = { bug: bug.id, idea: idea.id, praise: praise.id };
  });

  afterEach(async () => {
    await purgeAuditEvents(prisma, { actorId: staffActorId });
    await prisma.user.deleteMany({ where: { id: userId } });
  });
  afterAll(async () => {
    await removeStaff(prisma, staffActorId);
    await app?.close();
  });

  const staff = (path: string, init: RequestInit = {}) =>
    fetch(`${base}/api/admin/${path}`, { ...init, headers: { Authorization: `Bearer ${staffToken}`, ...init.headers } });
  const page = async (query = '') => (await (await staff(`feedback${query}`)).json()) as Page;

  it('lists newest first with kind counts, no email or user id, filtered by kind and topic', async () => {
    const all = await staff('feedback');
    expect(all.status).toBe(200);
    expect(all.headers.get('cache-control')).toBe('no-store');
    const body = (await all.json()) as Page;
    expect(body.items.map((i) => i.id)).toEqual([ids.praise, ids.idea, ids.bug]);
    expect(body.counts).toEqual({ all: 3, bug: 1, idea: 1, praise: 1 });
    expect(JSON.stringify(body)).not.toContain(email);
    expect(JSON.stringify(body)).not.toContain(userId);

    const bugs = await page('?kind=bug');
    expect(bugs.total).toBe(1);
    expect(bugs.counts.all).toBe(3); // tabs keep counting every kind
    const record = await page('?topic=record');
    expect(record.counts).toEqual({ all: 2, bug: 1, idea: 0, praise: 1 });
    expect((await staff('feedback?kind=nope')).status).toBe(400);
  });

  it('shows the reply email only when the user asked for a reply, and audits that read', async () => {
    const withEmail = (await (await staff(`feedback/${ids.bug}`)).json()) as Item;
    expect(withEmail.replyEmail).toBe(email);
    const without = (await (await staff(`feedback/${ids.idea}`)).json()) as Item;
    expect(without.replyEmail).toBeNull();
    const views = await prisma.auditEvent.findMany({ where: { actorId: staffActorId, action: 'staff.feedback_view' } });
    expect(views.map((v) => [v.targetType, v.targetId])).toEqual([['feedback', ids.bug]]);

    expect((await staff(`feedback/${randomUUID()}`)).status).toBe(404);
    expect((await staff('feedback/not-a-uuid')).status).toBe(400);
  });

  it('marks handled (keeping the first time), moves it out of the open list, and reopens', async () => {
    const handled = (await (await staff(`feedback/${ids.bug}/handled`, { method: 'PUT' })).json()) as Item;
    expect(handled.handledAt).not.toBeNull();
    const again = (await (await staff(`feedback/${ids.bug}/handled`, { method: 'PUT' })).json()) as Item;
    expect(again.handledAt).toBe(handled.handledAt);

    expect((await page()).items.map((i) => i.id)).not.toContain(ids.bug);
    expect((await page('?status=handled')).items.map((i) => i.id)).toEqual([ids.bug]);
    expect((await page('?status=all')).total).toBe(3);

    const reopened = (await (await staff(`feedback/${ids.bug}/handled`, { method: 'DELETE' })).json()) as Item;
    expect(reopened.handledAt).toBeNull();
    const actions = await prisma.auditEvent.findMany({
      where: { actorId: staffActorId, targetId: ids.bug },
      orderBy: { occurredAt: 'asc' },
    });
    expect(actions.map((a) => a.action)).toEqual(['staff.feedback_handle', 'staff.feedback_handle', 'staff.feedback_reopen']);
    expect((await staff(`feedback/${randomUUID()}/handled`, { method: 'PUT' })).status).toBe(404);
  });

  it('is staff only', async () => {
    expect((await fetch(`${base}/api/admin/feedback`)).status).toBe(401);
    expect((await fetch(`${base}/api/admin/feedback/${ids.bug}`)).status).toBe(401);
  });
});
