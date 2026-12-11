import { AppConfigReader } from '../app-config/app-config.reader';
import { HttpException, Inject, Injectable } from '@nestjs/common';
import { AVATAR_MAX_BYTES } from './profile.dto';
import { isValidIncomeBand, type DeclaredIncomeBand } from './domain/declared-income';
import {
  PROFILE_REPOSITORY,
  type ProfileUpdate,
  type ProfileRepository,
} from './domain/profile.repository';

/** Strings from the DTO (digits already checked) to a band; throws 400 when the band does not hold. */
function toBand(input: { minMinor: string; maxMinor: string | null }): DeclaredIncomeBand {
  const band = { minMinor: BigInt(input.minMinor), maxMinor: input.maxMinor === null ? null : BigInt(input.maxMinor) };
  if (!isValidIncomeBand(band)) throw error(400, 'VALIDATION_ERROR');
  return band;
}

function error(status: number, code: string) {
  return new HttpException(
    { error: { code, message: 'Profile request could not be completed' } },
    status,
  );
}

@Injectable()
export class ProfileService {
  constructor(
    @Inject(PROFILE_REPOSITORY) private readonly repository: ProfileRepository,
    private readonly config: AppConfigReader,
  ) {}

  async get(userId: string) {
    const profile = await this.repository.find(userId);
    if (!profile) throw error(401, 'SESSION_INVALID');
    return profile;
  }

  async options() {
    const intl = Intl as typeof Intl & {
      supportedValuesOf(key: string): string[];
    };
    return {
      currencies: await this.repository.currencies(),
      timezones: [
        ...new Set([
          'UTC',
          'Asia/Ho_Chi_Minh',
          ...intl.supportedValuesOf('timeZone'),
        ]),
      ].sort(),
    };
  }

  async saveOnboarding(
    userId: string,
    input: { currencyCode?: string; goals?: string[]; declaredIncome?: { minMinor: string; maxMinor: string | null } },
  ) {
    // BE-P6-003: only a currency the server lists.
    if (input.currencyCode !== undefined && !(await this.repository.currencies()).some(c => c.code === input.currencyCode)) {
      throw error(400, 'VALIDATION_ERROR');
    }
    const answers = {
      ...(input.currencyCode ? { currencyCode: input.currencyCode } : {}),
      ...(input.goals ? { goals: input.goals } : {}),
      ...(input.declaredIncome ? { declaredIncome: toBand(input.declaredIncome) } : {}),
    };
    // BE-P5-001: onboarding goal count from app config (`onboarding.maxGoals`).
    if (answers.goals && answers.goals.length > (await this.config.value('onboarding.maxGoals'))) {
      throw error(400, 'VALIDATION_ERROR');
    }
    if (!(await this.repository.saveOnboarding(userId, answers))) {
      throw error(401, 'SESSION_INVALID');
    }
  }

  /** BE-P6-002: `null` clears the declared income. */
  async saveDeclaredIncome(userId: string, input: { minMinor: string; maxMinor: string | null } | null) {
    const band = input === null ? null : toBand(input);
    if (!(await this.repository.saveDeclaredIncome(userId, band))) throw error(401, 'SESSION_INVALID');
  }

  async saveDisplayCurrency(userId: string, code: string | null) {
    if (code !== null && !(await this.repository.currencies()).some(c => c.code === code)) {
      throw error(400, 'VALIDATION_ERROR');
    }
    if (!(await this.repository.saveDisplayCurrency(userId, code))) throw error(401, 'SESSION_INVALID');
  }

  async saveAutoSuggest(userId: string, enabled: boolean) {
    if (!(await this.repository.saveAutoSuggest(userId, enabled))) throw error(401, 'SESSION_INVALID');
  }

  /** The decoded bytes must be a JPEG within the size limit (the check is on content, not on what the client claims). */
  async saveAvatar(userId: string, imageBase64: string) {
    const image = Buffer.from(imageBase64, 'base64');
    const jpeg = image.length > 3 && image[0] === 0xff && image[1] === 0xd8 && image[2] === 0xff;
    if (!jpeg || image.length > AVATAR_MAX_BYTES) throw error(400, 'VALIDATION_ERROR');
    if (!(await this.repository.saveAvatar(userId, image))) throw error(401, 'SESSION_INVALID');
  }

  async avatar(userId: string) {
    const avatar = await this.repository.readAvatar(userId);
    if (!avatar) throw error(404, 'NOT_FOUND');
    return avatar;
  }

  async deleteAvatar(userId: string) {
    await this.repository.deleteAvatar(userId);
  }

  async update(userId: string, profile: ProfileUpdate) {
    // Reject offsets and unknown zones; accept IANA aliases used by existing users.
    if (!/^(UTC|[A-Za-z_]+(?:\/[A-Za-z0-9_+-]+)+)$/.test(profile.timezone)) {
      throw error(400, 'VALIDATION_ERROR');
    }
    try {
      new Intl.DateTimeFormat('en', { timeZone: profile.timezone });
    } catch {
      throw error(400, 'VALIDATION_ERROR');
    }
    const nameMax = await this.config.value('profile.displayNameMaxLength');
    if (profile.displayName && profile.displayName.length > nameMax) throw error(400, 'VALIDATION_ERROR');
    const currencies = await this.repository.currencies();
    if (!currencies.some(c => c.code === profile.defaultCurrencyCode)) {
      throw error(400, 'VALIDATION_ERROR');
    }
    const saved = await this.repository.update(userId, profile);
    if (!saved) throw error(409, 'PROFILE_CONFLICT');
    return saved;
  }
}
