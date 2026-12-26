import { Inject, Injectable, Logger } from '@nestjs/common';
import { renderEmail, type RenderedEmail } from '../mail/domain/email-layout';
import { EMAIL_SENDER, type EmailSender } from '../mail/domain/email-sender';
import { ACCOUNT_REPOSITORY, type AccountRepository, type PausedAccount } from './domain/account.repository';
import { AccountService } from './account.service';

/** How long data is kept while core consent is withdrawn (privacy policy sections 3.3 and 7). */
export const PAUSED_RETENTION_MONTHS = 12;
/** The notice goes out this long before deletion; deletion waits until it has been out this long. */
export const PAUSED_NOTICE_DAYS = 30;
const DAY_MS = 86_400_000;
const BATCH = 50;

const monthsBefore = (from: Date, months: number) => {
  const date = new Date(from);
  date.setUTCMonth(date.getUTCMonth() - months);
  return date;
};
const monthsAfter = (from: Date, months: number) => monthsBefore(from, -months);

const day = (date: Date, locale: string) =>
  new Intl.DateTimeFormat(locale === 'en' ? 'en-GB' : 'vi-VN', { timeZone: 'Asia/Ho_Chi_Minh' }).format(date);

/** The only email about this: no link, nothing to click. Wording follows the policy. */
export function pausedNoticeEmail(account: PausedAccount): RenderedEmail & { subject: string } {
  const paused = day(account.pausedAt, account.locale);
  const deletion = day(monthsAfter(account.pausedAt, PAUSED_RETENTION_MONTHS), account.locale);
  if (account.locale === 'en') {
    return {
      subject: 'Freeva — Your account will be deleted soon',
      ...renderEmail({
        locale: 'en',
        heading: 'Your account will be deleted soon',
        paragraphs: [
          `You stopped allowing Freeva to process your data on ${paused}. Under the Privacy Policy, your account and data are deleted ` +
            `${PAUSED_RETENTION_MONTHS} months after that, on ${deletion}.`,
          'To keep them, open Freeva and choose "Allow again". To keep a copy, choose "Export data" in the app before that date.',
        ],
        notes: ['If you no longer need the account, you do not have to do anything.'],
      }),
    };
  }
  return {
    subject: 'Freeva — Tài khoản của bạn sắp bị xóa',
    ...renderEmail({
      locale: 'vi',
      heading: 'Tài khoản của bạn sắp bị xóa',
      paragraphs: [
        `Bạn đã ngừng cho phép Freeva xử lý dữ liệu từ ${paused}. Theo Chính sách bảo mật, tài khoản và dữ liệu sẽ bị xóa sau ` +
          `${PAUSED_RETENTION_MONTHS} tháng, tức ngày ${deletion}.`,
        'Để giữ lại, mở Freeva và chọn "Cho phép lại". Muốn lấy bản sao dữ liệu, chọn "Xuất dữ liệu" trong app trước ngày đó.',
      ],
      notes: ['Nếu không cần tài khoản nữa, bạn không phải làm gì.'],
    }),
  };
}

/**
 * BE-P6-005: what happens to an account whose owner stopped allowing processing and never came back.
 * 1) 30 days before the 12 months are up, one email. 2) After the 12 months, and only 30 days after that
 * email, the account is deleted exactly as when the person deletes it. Allowing again clears both marks.
 */
@Injectable()
export class PausedAccountService {
  private readonly logger = new Logger(PausedAccountService.name);

  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly account: AccountService,
    @Inject(EMAIL_SENDER) private readonly sender: EmailSender,
  ) {}

  async run(now = new Date()): Promise<{ warned: number; deleted: number }> {
    return { warned: await this.warn(now), deleted: await this.purge(now) };
  }

  async warn(now: Date): Promise<number> {
    const cutoff = new Date(monthsBefore(now, PAUSED_RETENTION_MONTHS).getTime() + PAUSED_NOTICE_DAYS * DAY_MS);
    let warned = 0;
    for (const account of await this.accounts.findPausedToWarn(cutoff, BATCH)) {
      try {
        await this.sender.send({ deliveryId: `paused-notice-${account.id}`, to: account.email, ...pausedNoticeEmail(account) });
        await this.accounts.markPausedWarned(account.id, now);
        warned += 1;
      } catch {
        // Tried again on the next run. Never log the address or the provider's message.
        this.logger.warn('paused.notice.failed');
      }
    }
    return warned;
  }

  async purge(now: Date): Promise<number> {
    const pausedBefore = monthsBefore(now, PAUSED_RETENTION_MONTHS);
    const warnedBefore = new Date(now.getTime() - PAUSED_NOTICE_DAYS * DAY_MS);
    let deleted = 0;
    for (const userId of await this.accounts.findPausedToPurge(pausedBefore, warnedBefore, BATCH)) {
      try {
        await this.account.remove(userId);
        deleted += 1;
      } catch {
        this.logger.warn('paused.purge.failed');
      }
    }
    return deleted;
  }
}
