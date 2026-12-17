import { AppConfigReader } from '../app-config/app-config.reader';
import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  HttpException,
  Inject,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import {
  AUTH_REPOSITORY,
  type AuthRepository,
  type Session,
  type SessionDevice,
  type TokenPurpose,
} from './domain/auth.repository';
import { TOKEN_TTL_MINUTES } from './auth-link';
import { AuthCrypto } from './infrastructure/auth-crypto';

/** Version of the Terms and Privacy policy people agree to at sign-up: the month the current docs/legal text takes effect (v1.0, 01/01/2027). */
export const TERMS_VERSION = '2027-01';

export const accepted = {
  message: 'If the account is eligible, an email will be sent.',
};
/** "Last used" on a session moves at most this often (one write per hour). */
const TOUCH_EVERY_MS = 60 * 60_000;

/** How recent an OAuth-only session must be to delete or export the account. */
export const REAUTH_WINDOW_MS = 10 * 60_000;

export const unauthorized = () =>
  new UnauthorizedException({
    error: {
      code: 'INVALID_CREDENTIALS',
      message: 'Invalid credentials',
    },
  });

/** WA-P7-E01: staff locked the account. Only said after a correct password. */
export const accountLocked = () =>
  new ForbiddenException({
    error: {
      code: 'ACCOUNT_LOCKED',
      message: 'This account is locked',
    },
  });

@Injectable()
export class AuthService {
  constructor(
    @Inject(AUTH_REPOSITORY) private readonly repository: AuthRepository,
    private readonly crypto: AuthCrypto,
    private readonly config: AppConfigReader,
  ) {}

  /**
   * BE-P5-001: minimum length for a new password from app config (`password.minLength`).
   * Login keeps the DTO floor so older passwords still sign in.
   */
  private async checkNewPassword(password: string) {
    if (password.length < (await this.config.value('password.minLength'))) {
      throw new BadRequestException({
        error: { code: 'VALIDATION_ERROR', message: 'Password is too short', details: [] },
      });
    }
  }

  private challenge(purpose: TokenPurpose) {
    const token = this.crypto.token();
    return {
      tokenHash: this.crypto.digest(token),
      encryptedToken: this.crypto.encrypt(token),
      expiresAt: new Date(Date.now() + TOKEN_TTL_MINUTES[purpose] * 60_000),
    };
  }

  async emailStep(email: string): Promise<{ nextStep: 'login' | 'register' }> {
    // MOB-P1-001: explicit email-first UX; return no user details or credentials.
    // Legacy accounts also go to login, never credential replacement via register.
    const user = await this.repository.findUser(email);
    return { nextStep: user ? 'login' : 'register' };
  }

  async register(email: string, password: string, locale?: 'vi' | 'en') {
    await this.checkNewPassword(password);
    const passwordHash = await this.crypto.hashPassword(password);
    const result = await this.repository.register(
      email,
      passwordHash,
      this.challenge('verify_email'),
      { acceptedAt: new Date(), version: TERMS_VERSION },
      locale,
    );
    if (result === 'exists')
      throw new ConflictException({
        error: {
          code: 'EMAIL_TAKEN',
          message: 'This email already has an account',
        },
      });
    return accepted;
  }

  async requestEmail(email: string, purpose: TokenPurpose) {
    await this.repository.issueChallenge(
      email,
      purpose,
      this.challenge(purpose),
    );
    return accepted;
  }

  /**
   * Tells the app whether a reset link can still be used, before the person types a new password.
   * Spends nothing: the token stays valid until `consume`. Same error as `consume` for an unknown,
   * used, replaced or expired token, so it reveals no more than trying to reset would.
   */
  async check(token: string, purpose: TokenPurpose): Promise<void> {
    if (!(await this.repository.peekChallenge(this.crypto.digest(token), purpose))) {
      throw new BadRequestException({
        error: { code: 'INVALID_TOKEN', message: 'Token is invalid or expired' },
      });
    }
  }

  async consume(
    token: string,
    purpose: TokenPurpose,
    password?: string,
  ): Promise<void> {
    if (password !== undefined) await this.checkNewPassword(password);
    const passwordHash =
      password === undefined
        ? undefined
        : await this.crypto.hashPassword(password);
    if (
      !(await this.repository.consumeChallenge(
        this.crypto.digest(token),
        purpose,
        passwordHash,
      ))
    ) {
      throw new BadRequestException({
        error: {
          code: 'INVALID_TOKEN',
          message: 'Token is invalid or expired',
        },
      });
    }
  }

  async login(email: string, password: string, device?: SessionDevice) {
    const user = await this.repository.findUser(email);
    const valid = await this.crypto.verifyPassword(
      user?.passwordHash ?? null,
      password,
    );
    if (!valid || !user?.passwordHash) throw unauthorized();
    if (user.lockedAt) throw accountLocked();
    const accessToken = this.crypto.token();
    const session = await this.repository.createSession(
      user.id,
      user.passwordHash,
      this.crypto.digest(accessToken),
      new Date(Date.now() + 7 * 24 * 60 * 60_000),
      device,
    );
    if (!session) throw unauthorized();
    return {
      accessToken,
      tokenType: 'Bearer' as const,
      expiresAt: session.expiresAt,
      sessionId: session.id,
    };
  }

  async authenticate(token: string) {
    if (!/^[a-f0-9]{64}$/.test(token)) throw unauthorized();
    const session = await this.repository.findSession(
      this.crypto.digest(token),
    );
    if (!session) throw unauthorized();
    const now = new Date();
    if (now.getTime() - session.lastUsedAt.getTime() >= TOUCH_EVERY_MS) {
      // Best effort: "Hoạt động …" on Phiên đăng nhập must never fail a request.
      await this.repository.touchSession(session.id, now).catch(() => {});
    }
    return session;
  }

  async sessions(userId: string, currentId: string) {
    return {
      sessions: (await this.repository.listSessions(userId)).map(
        ({
          id,
          createdAt,
          expiresAt,
          lastUsedAt,
          deviceName,
          platform,
          osVersion,
        }) => ({
          id,
          createdAt,
          expiresAt,
          lastUsedAt,
          deviceName,
          platform,
          osVersion,
          current: id === currentId,
        }),
      ),
    };
  }

  /**
   * Step-up check before deleting or exporting the whole account (SEC-P6-002),
   * so a stolen session token alone cannot wipe or download everything.
   * Accounts with a password must send it (403 INVALID_CREDENTIALS, limited
   * per user). OAuth-only accounts have none: their session must be fresh
   * (signed in within REAUTH_WINDOW_MS), else 403 REAUTH_REQUIRED.
   */
  async confirmIdentity(
    session: Pick<Session, 'userId' | 'createdAt'>,
    password: string | undefined,
    now = new Date(),
  ): Promise<void> {
    const user = await this.repository.findUserById(session.userId);
    if (!user) throw unauthorized();
    if (user.passwordHash) {
      await this.checkCurrentPassword(
        session.userId,
        'reauth',
        user.passwordHash,
        password ?? '',
      );
      return;
    }
    if (now.getTime() - session.createdAt.getTime() > REAUTH_WINDOW_MS) {
      throw new ForbiddenException({
        error: {
          code: 'REAUTH_REQUIRED',
          message: 'Sign in again to continue',
        },
      });
    }
  }

  /** Rate-limited (5 per 15 min per user and operation) current-password check; returns the verified hash. */
  private async checkCurrentPassword(
    userId: string,
    operation: 'change_password' | 'reauth',
    passwordHash: string | null,
    password: string,
  ): Promise<string> {
    const retry = await this.repository.takeRateLimit(
      this.crypto.rateKey(`user:${operation}:${userId}`),
      5,
      900,
    );
    if (retry > 0) {
      throw new HttpException(
        {
          error: {
            code: 'RATE_LIMITED',
            message: 'Too many attempts. Try again later.',
          },
        },
        429,
      );
    }
    const valid = await this.crypto.verifyPassword(passwordHash, password);
    if (!valid || !passwordHash) {
      throw new ForbiddenException({
        error: { code: 'INVALID_CREDENTIALS', message: 'Invalid credentials' },
      });
    }
    return passwordHash;
  }

  /**
   * Signed-in password change (DS-P2-003). A wrong current password is 403
   * (401 means "session expired" to clients); guesses are limited per user.
   */
  async changePassword(
    userId: string,
    sessionId: string,
    currentPassword: string,
    newPassword: string,
  ): Promise<void> {
    const user = await this.repository.findUserById(userId);
    const passwordHash = await this.checkCurrentPassword(
      userId,
      'change_password',
      user?.passwordHash ?? null,
      currentPassword,
    );
    await this.checkNewPassword(newPassword);
    if (currentPassword === newPassword) {
      throw new BadRequestException({
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Choose a different password',
          details: [],
        },
      });
    }
    const changed = await this.repository.changePassword(
      userId,
      passwordHash,
      await this.crypto.hashPassword(newPassword),
      sessionId,
    );
    if (!changed) {
      throw new ForbiddenException({
        error: { code: 'INVALID_CREDENTIALS', message: 'Invalid credentials' },
      });
    }
  }

  revoke(userId: string, sessionId?: string) {
    return this.repository.revoke(userId, sessionId);
  }
}
