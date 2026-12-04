import { randomBytes, randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import { configureHttp } from '../src/core/http/configure-http';
import { PrismaModule } from '../src/infrastructure/prisma/prisma.module';
import { PrismaService } from '../src/infrastructure/prisma/prisma.service';
import { FaqModule } from '../src/modules/faq/faq.module';
import { purgeAuditEvents } from './support/audit-purge';
import { removeStaff, seedStaffSession } from './support/staff-session';

const databaseUrl = process.env.AUTH_TEST_DATABASE_URL;
if (!databaseUrl || new URL(databaseUrl).pathname !== '/auth_test') {
  throw new Error('AUTH_TEST_DATABASE_URL must point to an isolated database named auth_test');
}
process.env.DATABASE_URL = databaseUrl;

type Item = { id: string; questionVi: string; questionEn: string | null; published: boolean; sortOrder: number; showInApp: boolean };
type PublicItem = { id: string; question: string; answer: string };

describe('WA-P7-E01 FAQ: public read and staff editing (HTTP + PostgreSQL)', () => {
  const staffToken = randomBytes(32).toString('hex');
  const staffActorId = randomUUID();
  let app: INestApplication;
  let prisma: PrismaService;
  let base: string;
  let seeded: { id: string; questionVi: string; questionEn: string | null; answerVi: string; answerEn: string | null; showInApp: boolean; showOnSupport: boolean; showOnHome: boolean; published: boolean; sortOrder: number }[];

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({ ignoreEnvFile: true, isGlobal: true, load: [() => ({
          NODE_ENV: 'test',
        })] }),
        PrismaModule, FaqModule,
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    configureHttp(app);
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
    prisma = app.get(PrismaService);
    await seedStaffSession(prisma, staffActorId, staffToken);
    // The migration's rows; restored after each test so other runs see the same list.
    seeded = await prisma.faqItem.findMany({ orderBy: { sortOrder: 'asc' } });
  });

  afterEach(async () => {
    await prisma.faqItem.deleteMany();
    await prisma.faqItem.createMany({ data: seeded });
    await purgeAuditEvents(prisma, { actorId: staffActorId });
  });
  afterAll(async () => {
    await removeStaff(prisma, staffActorId);
    await app?.close();
  });

  const staff = (path: string, init: RequestInit = {}) =>
    fetch(`${base}/api/admin/faq${path}`, {
      ...init,
      headers: { Authorization: `Bearer ${staffToken}`, 'Content-Type': 'application/json', ...init.headers },
    });
  const publicList = async (query: string) => {
    const response = await fetch(`${base}/api/v1/faq?${query}`);
    expect(response.status).toBe(200);
    return ((await response.json()) as { items: PublicItem[] }).items;
  };
  const body = (over: Record<string, unknown> = {}) =>
    JSON.stringify({
      questionVi: 'Câu mới?', answerVi: 'Trả lời.', questionEn: '', answerEn: null,
      showInApp: true, showOnSupport: false, showOnHome: false, published: false, ...over,
    });

  it('seeds today’s texts: 6 in the app, 8 on Hỏi đáp, 3 on the home page, English when asked', async () => {
    const appVi = await publicList('placement=app');
    expect(appVi).toHaveLength(6);
    expect(appVi[3]).toMatchObject({ question: 'Tháng tài chính là gì?' });
    expect((await publicList('placement=app&locale=en'))[3].question).toBe('What is a financial month?');
    expect(await publicList('placement=web_support')).toHaveLength(8);
    expect((await publicList('placement=web_home')).map((i) => i.question)[0]).toBe('Có cần liên kết tài khoản ngân hàng không?');
    expect((await fetch(`${base}/api/v1/faq?placement=nowhere`)).status).toBe(400);
  });

  it('keeps drafts out, publishes on save, falls back to Vietnamese, audits every change', async () => {
    const created = await staff('', { method: 'POST', body: body() });
    expect(created.status).toBe(201);
    const draft = (await created.json()) as Item;
    expect(draft).toMatchObject({ published: false, questionEn: null, sortOrder: 12 });
    expect((await publicList('placement=app')).map((i) => i.id)).not.toContain(draft.id);

    const saved = await staff(`/${draft.id}`, { method: 'PUT', body: body({ published: true }) });
    expect(saved.status).toBe(200);
    const shown = await publicList('placement=app&locale=en');
    expect(shown.at(-1)).toEqual({ id: draft.id, question: 'Câu mới?', answer: 'Trả lời.' });
    expect((await publicList('placement=web_support')).map((i) => i.id)).not.toContain(draft.id);

    expect((await staff(`/${draft.id}`, { method: 'DELETE' })).status).toBe(204);
    expect((await staff(`/${draft.id}`, { method: 'DELETE' })).status).toBe(404);
    const actions = await prisma.auditEvent.findMany({ where: { actorId: staffActorId }, orderBy: { occurredAt: 'asc' } });
    expect(actions.map((a) => a.action)).toEqual(['staff.faq_create', 'staff.faq_update', 'staff.faq_delete']);
    expect(actions.every((a) => a.targetType === 'faq' && a.targetId === draft.id)).toBe(true);
  });

  it('rejects bad input', async () => {
    expect((await staff('', { method: 'POST', body: body({ questionVi: '  ' }) })).status).toBe(400);
    expect((await staff('', { method: 'POST', body: body({ answerVi: 'x'.repeat(2001) }) })).status).toBe(400);
    expect((await staff('', { method: 'POST', body: body({ extra: 1 }) })).status).toBe(400);
    expect((await staff(`/${randomUUID()}`, { method: 'PUT', body: body() })).status).toBe(404);
    expect((await staff('/not-a-uuid', { method: 'PUT', body: body() })).status).toBe(400);
  });

  it('reorders the whole list only when every id is given once', async () => {
    const { items } = (await (await staff('')).json()) as { items: Item[] };
    const reversed = items.map((i) => i.id).reverse();
    const response = await staff('/order', { method: 'PUT', body: JSON.stringify({ ids: reversed }) });
    expect(response.status).toBe(200);
    const after = (await response.json()) as { items: Item[] };
    expect(after.items.map((i) => i.id)).toEqual(reversed);
    expect((await publicList('placement=web_home'))[0].question).toBe('Đang dùng app khác, chuyển qua được không?');

    expect((await staff('/order', { method: 'PUT', body: JSON.stringify({ ids: reversed.slice(1) }) })).status).toBe(400);
    expect((await staff('/order', { method: 'PUT', body: JSON.stringify({ ids: [...reversed.slice(1), randomUUID()] }) })).status).toBe(400);
    expect(await prisma.auditEvent.count({ where: { actorId: staffActorId, action: 'staff.faq_reorder' } })).toBe(1);
  });

  it('is staff only for editing', async () => {
    expect((await fetch(`${base}/api/admin/faq`)).status).toBe(401);
    expect((await fetch(`${base}/api/admin/faq`, { method: 'POST', body: body(), headers: { 'Content-Type': 'application/json' } })).status).toBe(401);
  });
});
