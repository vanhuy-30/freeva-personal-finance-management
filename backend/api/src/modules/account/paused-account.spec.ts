import { PAUSED_NOTICE_DAYS, PausedAccountService, pausedNoticeEmail } from './paused-account.service';
import type { PausedAccount } from './domain/account.repository';

const DAY = 86_400_000;
const now = new Date('2027-12-20T00:00:00Z');
const account: PausedAccount = { id: 'u1', email: 'a@example.test', locale: 'vi', pausedAt: new Date('2026-12-30T00:00:00Z') };

function setup(overrides: Record<string, unknown> = {}) {
  const repo = {
    findPausedToWarn: jest.fn().mockResolvedValue([account]),
    markPausedWarned: jest.fn().mockResolvedValue(undefined),
    findPausedToPurge: jest.fn().mockResolvedValue(['u2', 'u3']),
    ...overrides,
  };
  const sender = { send: jest.fn().mockResolvedValue(undefined) };
  const accounts = { remove: jest.fn().mockResolvedValue(undefined) };
  const service = new PausedAccountService(repo as never, accounts as never, sender as never);
  return { repo, sender, accounts, service };
}

describe('BE-P6-005 paused account retention', () => {
  it('warns 30 days before the 12 months end, then marks the notice', async () => {
    const { repo, sender, service } = setup();
    expect(await service.warn(now)).toBe(1);
    const [cutoff] = repo.findPausedToWarn.mock.calls[0];
    // paused before 2026-12-20 + 30 days = 2027-01-19: that is 11 months and a day or so ago.
    expect(cutoff.toISOString()).toBe(new Date(new Date('2026-12-20T00:00:00Z').getTime() + PAUSED_NOTICE_DAYS * DAY).toISOString());
    expect(sender.send).toHaveBeenCalledWith(expect.objectContaining({ to: 'a@example.test', deliveryId: 'paused-notice-u1' }));
    expect(repo.markPausedWarned).toHaveBeenCalledWith('u1', now);
  });

  it('keeps the account unmarked when the email fails, so the next run retries', async () => {
    const { repo, sender, service } = setup();
    sender.send.mockRejectedValueOnce(new Error('smtp down a@example.test'));
    expect(await service.warn(now)).toBe(0);
    expect(repo.markPausedWarned).not.toHaveBeenCalled();
  });

  it('deletes only accounts paused 12 months and warned at least 30 days ago', async () => {
    const { repo, accounts, service } = setup();
    expect(await service.purge(now)).toBe(2);
    const [pausedBefore, warnedBefore] = repo.findPausedToPurge.mock.calls[0];
    expect(pausedBefore.toISOString()).toBe('2026-12-20T00:00:00.000Z');
    expect(warnedBefore.toISOString()).toBe(new Date(now.getTime() - 30 * DAY).toISOString());
    expect(accounts.remove.mock.calls).toEqual([['u2'], ['u3']]);
  });

  it('one failed deletion does not stop the rest', async () => {
    const { accounts, service } = setup();
    accounts.remove.mockRejectedValueOnce(new Error('db'));
    expect(await service.purge(now)).toBe(1);
    expect(accounts.remove).toHaveBeenCalledTimes(2);
  });

  it('the notice says the date, has no link, and follows the account language', () => {
    const vi = pausedNoticeEmail(account);
    expect(vi.text).toContain('30/12/2026');
    expect(vi.text).toContain('30/12/2027');
    expect(vi.text).not.toMatch(/https?:/);
    expect(vi.html).toContain('30/12/2027');
    expect(vi.html).not.toContain('<a ');
    const en = pausedNoticeEmail({ ...account, locale: 'en' });
    expect(en.subject).toContain('deleted');
    expect(en.text).toContain('12 months');
  });
});
