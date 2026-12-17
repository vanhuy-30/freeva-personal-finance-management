import { AccountService, maskEmail } from './account.service';
import { toAccountExport, type ExportSource } from './domain/account-export';
import { AccountPrivacyError } from './domain/account-privacy';
import { PrismaAccountRepository } from './infrastructure/prisma-account.repository';

const at = new Date('2026-10-12T06:00:00.000Z');
const day = new Date('2026-10-12T00:00:00.000Z');
const id = '11111111-1111-4111-8111-111111111111';
const clientId = '22222222-2222-4222-8222-222222222222';

function source(): ExportSource {
  return {
    schemaVersion: 1,
    exportedAt: at,
    user: {
      id, email: 'owner@example.test', locale: 'vi', timezone: 'Asia/Ho_Chi_Minh', defaultCurrencyCode: 'VND',
      displayName: null, fiscalMonthStartDay: 1,
      onboardingGoals: ['save', 'budget'], declaredIncomeMinMinor: 10000000n, declaredIncomeMaxMinor: 20000000n, declaredIncomeCurrencyCode: 'VND', displayCurrencyCode: 'USD',
      emailVerifiedAt: at, categoriesInitializedAt: null, categoriesSupplementedAt: null, autoSuggestEnabled: false, createdAt: at, updatedAt: at,
    },
    oauthProviders: ['apple', 'google'],
    financialAccounts: [{
      id, clientId, name: 'Cash', type: 'cash', currencyCode: 'VND', initialBalanceMinor: 9007199254740993n,
      sortOrder: 0, archivedAt: null, creditLimitMinor: null, statementCloseDay: null, paymentDueDay: null,
      minimumPaymentMinor: null, version: 1, createdAt: at, updatedAt: at,
    }],
    categoryGroups: [],
    categories: [],
    tags: [],
    fxQuotes: [{
      id, clientId, fromCode: 'USD', toCode: 'VND', rate: '25000.00000000', quotedAt: at, source: 'manual',
      version: 1, createdAt: at, updatedAt: at,
    }],
    fxRates: [{ fromCode: 'USD', toCode: 'VND', rate: '25000.00000000', quotedAt: at, createdAt: at, updatedAt: at }],
    recurringRules: [],
    budget: null,
    budgetMonths: [],
    goals: [],
    goalEntries: [],
    loans: [],
    loanPayments: [],
    personalDebts: [],
    personalDebtPayments: [],
    investments: [],
    investmentTrades: [],
    investmentPrices: [],
    cardInstallmentPlans: [],
    importBatches: [],
    categorySuggestionMappings: [{ id, merchant: 'Highlands Coffee', categoryId: clientId, createdAt: at, updatedAt: at }],
    consents: [{ purpose: 'core', granted: true, version: '2027-01', source: 'first', createdAt: at }],
    notificationPreferences: null,
    notifications: [],
    transactions: [{
      id, clientId, type: 'expense', amountMinor: -150000n, currencyCode: 'VND', occurredOn: day, occurredTime: '12:40',
      accountId: id, categoryId: null, transferGroupId: null, refundOfId: null, fxQuoteId: null, recurringRuleId: null,
      notes: 'cafe', merchant: 'WinMart',
      deletedAt: at, tagIds: [clientId, id], version: 2, createdAt: at, updatedAt: at,
    }],
  };
}

describe('BE-P1-010 account export mapping', () => {
  it('BE-P6-002 exports the declared income band, open top band and none', () => {
    const open = source();
    open.user = { ...open.user, declaredIncomeMinMinor: 40000000n, declaredIncomeMaxMinor: null, declaredIncomeCurrencyCode: 'VND' };
    expect(toAccountExport(open).profile.declaredIncome).toEqual({ minMinor: '40000000', maxMinor: null, currencyCode: 'VND' });
    const none = source();
    none.user = { ...none.user, declaredIncomeMinMinor: null, declaredIncomeMaxMinor: null };
    expect(toAccountExport(none).profile.declaredIncome).toBeNull();
  });

  it('serializes money as strings and keeps a deleted transaction', () => {
    const snapshot = toAccountExport(source());
    expect(snapshot).toMatchObject({
      schemaVersion: 1,
      userId: id,
      oauthProviders: ['apple', 'google'],
      profile: {
        email: 'owner@example.test', emailVerifiedAt: at.toISOString(), categoriesInitializedAt: null,
        onboardingGoals: ['save', 'budget'], declaredIncome: { minMinor: '10000000', maxMinor: '20000000', currencyCode: 'VND' }, displayCurrencyCode: 'USD',
        autoSuggestEnabled: false,
      },
      categorySuggestionMappings: [{ id, merchant: 'Highlands Coffee', categoryId: clientId, createdAt: at.toISOString(), updatedAt: at.toISOString() }],
      consents: [{ purpose: 'core', granted: true, version: '2027-01', source: 'first', createdAt: at.toISOString() }],
      financialAccounts: [{
        initialBalanceMinor: '9007199254740993', creditLimitMinor: null, minimumPaymentMinor: null,
      }],
      fxQuotes: [{ rate: '25000.00000000' }],
      fxRates: [{ fromCode: 'USD', toCode: 'VND', rate: '25000.00000000', quotedAt: at.toISOString() }],
      transactions: [{
        amountMinor: '-150000', occurredOn: '2026-10-12', occurredTime: '12:40', deletedAt: at.toISOString(), merchant: 'WinMart',
        tagIds: [clientId, id].sort(),
      }],
    });
    expect(JSON.stringify(snapshot)).not.toContain('passwordHash');
    expect(snapshot.transactions[0].tagIds).toEqual([id, clientId].sort());
  });
});

describe('BE-P1-010 account service', () => {
  const snapshot = toAccountExport(source());
  const repository = {
    exportForUser: jest.fn(),
    deleteAccount: jest.fn(),
    findDeletionEmail: jest.fn(),
    deleteAccountByToken: jest.fn(),
    findPausedToWarn: jest.fn(),
    markPausedWarned: jest.fn(),
    findPausedToPurge: jest.fn(),
  };
  const oauth = { revokeStored: jest.fn() };
  const service = new AccountService(repository, oauth as never);
  const apple = { provider: 'apple' as const, clientId: 'com.vanhuy.freeva', refreshTokenEncrypted: 'enc' };

  beforeEach(() => {
    repository.exportForUser.mockReset();
    repository.deleteAccount.mockReset();
    oauth.revokeStored.mockReset();
  });

  it('returns the snapshot and rejects a missing owner without inventing data', async () => {
    repository.exportForUser.mockResolvedValueOnce(snapshot);
    await expect(service.export(id)).resolves.toBe(snapshot);
    repository.exportForUser.mockResolvedValueOnce(null);
    await expect(service.export(id)).rejects.toMatchObject({ code: 'SESSION_INVALID' });
    repository.exportForUser.mockRejectedValueOnce(new AccountPrivacyError('ACCOUNT_UNAVAILABLE'));
    await expect(service.export(id)).rejects.toMatchObject({ code: 'ACCOUNT_UNAVAILABLE' });
  });

  it('does not report deletion when the repository refuses or fails', async () => {
    repository.deleteAccount.mockResolvedValueOnce([]);
    await expect(service.remove(id)).resolves.toBeUndefined();
    repository.deleteAccount.mockResolvedValueOnce(null);
    await expect(service.remove(id)).rejects.toMatchObject({ code: 'SESSION_INVALID' });
    repository.deleteAccount.mockRejectedValueOnce(new Error('audit down'));
    await expect(service.remove(id)).rejects.toThrow('audit down');
    expect(oauth.revokeStored).toHaveBeenCalledTimes(1);
  });

  it('BE-P6-004 revokes the Apple token only after the account is gone', async () => {
    repository.deleteAccount.mockResolvedValueOnce([apple]);
    await service.remove(id);
    expect(oauth.revokeStored).toHaveBeenCalledWith([apple]);
    expect(repository.deleteAccount.mock.invocationCallOrder[0]).toBeLessThan(oauth.revokeStored.mock.invocationCallOrder[0]);
    repository.deleteAccountByToken.mockResolvedValueOnce([apple]);
    await service.removeByToken('h');
    expect(oauth.revokeStored).toHaveBeenLastCalledWith([apple]);
  });

  it('BE-P2-102 shows the masked owner of a live deletion link and rejects a dead one', async () => {
    repository.findDeletionEmail.mockResolvedValueOnce('minh@gmail.com');
    await expect(service.deletionEmail('h')).resolves.toEqual({ email: 'mi•••@gmail.com' });
    repository.findDeletionEmail.mockResolvedValueOnce(null);
    await expect(service.deletionEmail('h')).rejects.toMatchObject({ response: { error: { code: 'INVALID_TOKEN' } } });
  });

  it('BE-P2-102 deletes by link only when the repository spent the token', async () => {
    repository.deleteAccountByToken.mockResolvedValueOnce([]);
    await expect(service.removeByToken('h')).resolves.toBeUndefined();
    repository.deleteAccountByToken.mockResolvedValueOnce(null);
    await expect(service.removeByToken('h')).rejects.toMatchObject({ status: 400 });
    expect(oauth.revokeStored).toHaveBeenCalledTimes(1);
  });
});

describe('BE-P2-102 maskEmail', () => {
  it.each([
    ['minh@gmail.com', 'mi•••@gmail.com'],
    ['ab@x.vn', 'a•••@x.vn'],
    ['a@x.vn', 'a•••@x.vn'],
    ['broken', '•••'],
  ])('%s → %s', (email, masked) => {
    expect(maskEmail(email)).toBe(masked);
  });
});

describe('BE-P1-010 account repository audit', () => {
  function tx() {
    return {
      $queryRaw: jest.fn().mockResolvedValue([{ id }]),
      $executeRaw: jest.fn().mockResolvedValue(0),
      schemaMeta: { findUnique: jest.fn().mockResolvedValue({ version: 1 }) },
      user: {
        findUnique: jest.fn().mockResolvedValue({
          id, email: 'owner@example.test', locale: 'vi', timezone: 'Asia/Ho_Chi_Minh', defaultCurrencyCode: 'VND',
          displayName: null, fiscalMonthStartDay: 1, onboardingGoals: [], declaredIncomeMinMinor: null, declaredIncomeMaxMinor: null, declaredIncomeCurrencyCode: null, displayCurrencyCode: null,
          emailVerifiedAt: null, categoriesInitializedAt: null, categoriesSupplementedAt: null, createdAt: at, updatedAt: at,
          oauthIdentities: [{ provider: 'google' }],
        }),
        delete: jest.fn(),
      },
      oAuthIdentity: { findMany: jest.fn().mockResolvedValue([]) },
      financialAccount: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      categoryGroup: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      category: { findMany: jest.fn().mockResolvedValue([]), updateMany: jest.fn(), deleteMany: jest.fn() },
      tag: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      fxQuote: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      userFxRate: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      recurringRule: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      recurringOccurrence: { deleteMany: jest.fn() },
      budget: { findUnique: jest.fn().mockResolvedValue(null), deleteMany: jest.fn() },
      budgetMonth: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      goal: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      goalEntry: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      loan: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      loanPayment: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      investment: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      investmentTrade: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      investmentPrice: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      personalDebt: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      cardInstallmentPlan: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      importBatch: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      categorySuggestionMapping: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      userConsent: { findMany: jest.fn().mockResolvedValue([]) },
      personalDebtPayment: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      notificationPreference: { findUnique: jest.fn().mockResolvedValue(null), deleteMany: jest.fn() },
      inAppNotification: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      pushToken: { deleteMany: jest.fn() },
      transaction: { findMany: jest.fn().mockResolvedValue([]), deleteMany: jest.fn() },
      transactionTag: { deleteMany: jest.fn() },
      auditEvent: { create: jest.fn() },
    };
  }

  function repository(client: ReturnType<typeof tx>) {
    const prisma = { $transaction: jest.fn(async (fn: (value: typeof client) => Promise<unknown>) => fn(client)) };
    return new PrismaAccountRepository(prisma as never);
  }

  it('writes export audit before returning data and omits secrets', async () => {
    const client = tx();
    const snapshot = await repository(client).exportForUser(id);
    expect(client.auditEvent.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ action: 'user.data_export', actorId: id, targetId: id, outcome: 'success' }),
    });
    expect(snapshot?.profile.email).toBe('owner@example.test');
    expect(snapshot).not.toHaveProperty('passwordHash');
    expect(JSON.stringify(snapshot)).not.toContain('subject');
  });

  it('does not return an export when audit fails or the schema row is missing', async () => {
    const failed = tx();
    failed.auditEvent.create.mockRejectedValue(new Error('audit down'));
    await expect(repository(failed).exportForUser(id)).rejects.toThrow('audit down');

    const missing = tx();
    missing.schemaMeta.findUnique.mockResolvedValue(null);
    await expect(repository(missing).exportForUser(id)).rejects.toBeInstanceOf(AccountPrivacyError);
    expect(missing.auditEvent.create).not.toHaveBeenCalled();

    const absent = tx();
    absent.$queryRaw.mockResolvedValue([]);
    await expect(repository(absent).exportForUser(id)).resolves.toBeNull();
    expect(absent.auditEvent.create).not.toHaveBeenCalled();
  });

  it('deletes the user only after the audit row is written', async () => {
    const client = tx();
    await expect(repository(client).deleteAccount(id)).resolves.toEqual([]);
    expect(client.auditEvent.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ action: 'user.account_delete', actorType: 'user', outcome: 'success' }),
    });
    expect(client.user.delete).toHaveBeenCalledWith({ where: { id } });
    expect(client.auditEvent.create.mock.invocationCallOrder[0]).toBeLessThan(client.user.delete.mock.invocationCallOrder[0]);

    const failed = tx();
    failed.auditEvent.create.mockRejectedValue(new Error('audit down'));
    await expect(repository(failed).deleteAccount(id)).rejects.toThrow('audit down');
    expect(failed.user.delete).not.toHaveBeenCalled();

    const absent = tx();
    absent.$queryRaw.mockResolvedValue([]);
    await expect(repository(absent).deleteAccount(id)).resolves.toBeNull();
    expect(absent.auditEvent.create).not.toHaveBeenCalled();
    expect(absent.user.delete).not.toHaveBeenCalled();
  });

  it('BE-P6-004 hands back the stored Apple token read before the user row goes', async () => {
    const client = tx();
    const stored = { provider: 'apple', clientId: 'com.vanhuy.freeva', refreshTokenEncrypted: 'enc' };
    client.oAuthIdentity.findMany.mockResolvedValue([stored]);
    await expect(repository(client).deleteAccount(id)).resolves.toEqual([stored]);
    expect(client.oAuthIdentity.findMany.mock.invocationCallOrder[0]).toBeLessThan(client.user.delete.mock.invocationCallOrder[0]);
  });
});
