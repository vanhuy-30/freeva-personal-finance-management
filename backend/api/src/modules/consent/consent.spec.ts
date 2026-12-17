import { Controller, Get, INestApplication, UseGuards, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { AllowWhenPaused } from '../auth/allow-when-paused';
import { AuthGuard } from '../auth/auth.guard';
import { AuthService } from '../auth/auth.service';
import { ConsentController } from './consent.controller';
import { ConsentService } from './consent.service';
import {
  CONSENT_REPOSITORY, CONSENT_VERSION, consentStatus,
  type ConsentPurpose, type ConsentRecord, type ConsentRepository,
} from './domain/consent';

@Controller('v1/probe')
@UseGuards(AuthGuard)
class ProbeController {
  @Get() data() { return { ok: true }; }
  @Get('open') @AllowWhenPaused() open() { return { ok: true }; }
}

/** Same rules as PrismaConsentRepository, kept in memory (the Prisma one is covered by consent.integration-spec). */
function memoryRepo() {
  const rows: Array<ConsentRecord & { userId: string }> = [];
  const paused = new Set<string>();
  const pushDropped: string[] = [];
  const latest = (userId: string) => {
    const out: Partial<Record<ConsentPurpose, ConsentRecord>> = {};
    for (const row of rows) if (row.userId === userId) out[row.purpose] = row;
    return out;
  };
  const add = (userId: string, purpose: ConsentPurpose, granted: boolean, source: ConsentRecord['source']) =>
    rows.push({ userId, purpose, granted, source, version: CONSENT_VERSION, createdAt: new Date() });
  const repo: ConsentRepository = {
    latest: async userId => (userId === 'gone' ? null : latest(userId)),
    grant: async (userId, input) => {
      const source = latest(userId).core ? 'reconsent' : 'first';
      add(userId, 'core', true, source);
      add(userId, 'auto_suggest', input.autoSuggest, source);
      add(userId, 'diagnostics', input.diagnostics, source);
      paused.delete(userId);
    },
    setOptional: async (userId, purpose, granted) => {
      const status = consentStatus(latest(userId).core);
      if (status !== 'active') return status;
      if ((latest(userId)[purpose]?.granted ?? false) !== granted) add(userId, purpose, granted, 'settings');
      return 'ok';
    },
    withdraw: async userId => {
      const current = latest(userId);
      if (current.core?.granted === false) return;
      add(userId, 'core', false, 'settings');
      for (const p of ['auto_suggest', 'diagnostics'] as const) if (current[p]?.granted) add(userId, p, false, 'settings');
      paused.add(userId);
      pushDropped.push(userId);
    },
  };
  return { repo, paused, pushDropped, rows };
}

describe('BE-P6-005 consent HTTP contract', () => {
  let app: INestApplication;
  let base: string;
  const memory = memoryRepo();

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      controllers: [ConsentController, ProbeController],
      providers: [
        ConsentService, AuthGuard,
        { provide: CONSENT_REPOSITORY, useValue: memory.repo },
        {
          provide: AuthService,
          useValue: {
            authenticate: async (token: string) => {
              const userId = token[0] === 'a' ? 'owner' : 'gone';
              return { id: 's', userId, dataPaused: memory.paused.has(userId) };
            },
          },
        },
      ],
    }).compile();
    app = module.createNestApplication();
    app.setGlobalPrefix('api');
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true }));
    await app.listen(0, '127.0.0.1');
    base = await app.getUrl();
  });
  afterAll(async () => app?.close());

  const call = async (method: string, path: string, body?: object, token = 'a'.repeat(64)) => {
    const response = await fetch(`${base}/api/v1/${path}`, {
      method,
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
      body: body ? JSON.stringify(body) : undefined,
    });
    return { status: response.status, body: await response.json().catch(() => null), cache: response.headers.get('cache-control') };
  };

  it('asks for consent until the person agrees, then keeps a history per purpose', async () => {
    const first = await call('GET', 'consents');
    expect(first.status).toBe(200);
    expect(first.cache).toBe('no-store');
    expect(first.body).toMatchObject({ version: CONSENT_VERSION, status: 'required', purposes: { core: { granted: false, at: null } } });

    const granted = await call('PUT', 'consents', { version: CONSENT_VERSION, autoSuggest: true, diagnostics: false });
    expect(granted.status).toBe(200);
    expect(granted.body).toMatchObject({
      status: 'active',
      purposes: { core: { granted: true }, autoSuggest: { granted: true }, diagnostics: { granted: false } },
    });
    expect(memory.rows.map(r => `${r.purpose}:${r.granted}:${r.source}`)).toEqual([
      'core:true:first', 'auto_suggest:true:first', 'diagnostics:false:first',
    ]);
  });

  it('refuses a version the person did not see and unknown input', async () => {
    const stale = await call('PUT', 'consents', { version: '2020-01', autoSuggest: false, diagnostics: false });
    expect(stale.status).toBe(409);
    expect(stale.body.error.code).toBe('CONSENT_VERSION_MISMATCH');
    expect((await call('PUT', 'consents', { version: CONSENT_VERSION, autoSuggest: 'yes', diagnostics: false })).status).toBe(400);
    expect((await call('PUT', 'consents/marketing', { granted: true })).status).toBe(400);
    expect((await call('PUT', 'consents/core', { granted: true })).status).toBe(400);
  });

  it('switches one optional purpose and records it only when it changes', async () => {
    const before = memory.rows.length;
    const off = await call('PUT', 'consents/auto_suggest', { granted: false });
    expect(off.body.purposes.autoSuggest.granted).toBe(false);
    await call('PUT', 'consents/auto_suggest', { granted: false });
    expect(memory.rows.length).toBe(before + 1);
    expect((await call('PUT', 'consents/diagnostics', { granted: true })).body.purposes.diagnostics.granted).toBe(true);
  });

  it('withdrawing core pauses everything but consent, keeps data, and turns optional purposes off', async () => {
    expect((await call('GET', 'probe')).status).toBe(200);
    const withdrawn = await call('PUT', 'consents/core', { granted: false });
    expect(withdrawn.status).toBe(200);
    expect(withdrawn.body).toMatchObject({
      status: 'paused',
      purposes: { core: { granted: false }, autoSuggest: { granted: false }, diagnostics: { granted: false } },
    });
    expect(memory.pushDropped).toEqual(['owner']);

    const blocked = await call('GET', 'probe');
    expect(blocked.status).toBe(403);
    expect(blocked.body.error.code).toBe('CONSENT_WITHDRAWN');
    expect((await call('GET', 'probe/open')).status).toBe(200);
    expect((await call('GET', 'consents')).status).toBe(200);

    const toggle = await call('PUT', 'consents/diagnostics', { granted: true });
    expect(toggle.status).toBe(403);
    expect(toggle.body.error.code).toBe('CONSENT_WITHDRAWN');

    const rows = memory.rows.length;
    await call('PUT', 'consents/core', { granted: false });
    expect(memory.rows.length).toBe(rows);
  });

  it('allowing again lifts the pause and records a reconsent', async () => {
    const again = await call('PUT', 'consents', { version: CONSENT_VERSION, autoSuggest: false, diagnostics: false });
    expect(again.body.status).toBe('active');
    expect(memory.rows.at(-1)).toMatchObject({ purpose: 'diagnostics', source: 'reconsent' });
    expect((await call('GET', 'probe')).status).toBe(200);
  });

  it('answers 404 for an account that no longer exists', async () => {
    expect((await call('GET', 'consents', undefined, 'b'.repeat(64))).status).toBe(404);
  });
});

describe('consentStatus', () => {
  const core = (granted: boolean, version: string): ConsentRecord => ({ purpose: 'core', granted, version, source: 'first', createdAt: new Date() });
  it('maps the latest core record', () => {
    expect(consentStatus(undefined)).toBe('required');
    expect(consentStatus(core(true, CONSENT_VERSION))).toBe('active');
    expect(consentStatus(core(true, '2020-01'))).toBe('required');
    expect(consentStatus(core(false, CONSENT_VERSION))).toBe('paused');
  });
});
