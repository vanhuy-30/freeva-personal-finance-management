import { BadRequestException, Inject, Injectable } from '@nestjs/common';
import { OAuthService } from '../auth/oauth.service';
import { AccountPrivacyError } from './domain/account-privacy';
import { ACCOUNT_REPOSITORY, type AccountRepository } from './domain/account.repository';

@Injectable()
export class AccountService {
  constructor(
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly oauth: OAuthService,
  ) {}

  async export(userId: string) {
    const snapshot = await this.accounts.exportForUser(userId);
    if (!snapshot) throw new AccountPrivacyError('SESSION_INVALID');
    return snapshot;
  }

  async remove(userId: string): Promise<void> {
    const tokens = await this.accounts.deleteAccount(userId);
    if (!tokens) throw new AccountPrivacyError('SESSION_INVALID');
    await this.oauth.revokeStored(tokens);
  }

  /** BE-P2-102: the confirm page shows whose account will go, masked. */
  async deletionEmail(tokenHash: string): Promise<{ email: string }> {
    const email = await this.accounts.findDeletionEmail(tokenHash);
    if (!email) throw invalidToken();
    return { email: maskEmail(email) };
  }

  /** BE-P2-102: same deletion as `DELETE /v1/account`, proven by the emailed link instead of a session. */
  async removeByToken(tokenHash: string): Promise<void> {
    const tokens = await this.accounts.deleteAccountByToken(tokenHash);
    if (!tokens) throw invalidToken();
    await this.oauth.revokeStored(tokens);
  }
}

const invalidToken = () =>
  new BadRequestException({ error: { code: 'INVALID_TOKEN', message: 'Token is invalid or expired' } });

/** `minh@gmail.com` → `mi•••@gmail.com`: enough to recognise, not enough to harvest. */
export function maskEmail(email: string): string {
  const at = email.lastIndexOf('@');
  if (at < 1) return '•••';
  const local = email.slice(0, at);
  return `${local.slice(0, Math.min(2, local.length - 1) || 1)}•••${email.slice(at)}`;
}
