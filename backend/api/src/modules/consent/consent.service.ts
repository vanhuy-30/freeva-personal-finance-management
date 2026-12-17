import { BadRequestException, ConflictException, ForbiddenException, Inject, Injectable, NotFoundException } from '@nestjs/common';
import { consentWithdrawn } from '../auth/auth.guard';
import {
  CONSENT_REPOSITORY, CONSENT_VERSION, consentStatus,
  type ConsentPurpose, type ConsentRecord, type ConsentRepository, type OptionalPurpose,
} from './domain/consent';

const err = (Type: typeof ConflictException | typeof ForbiddenException, code: string, message: string) =>
  new Type({ error: { code, message, details: [] } });

const view = (record: ConsentRecord | undefined) => ({
  granted: record?.granted ?? false,
  at: record ? record.createdAt.toISOString() : null,
  version: record?.version ?? null,
});

@Injectable()
export class ConsentService {
  constructor(@Inject(CONSENT_REPOSITORY) private readonly repository: ConsentRepository) {}

  async get(userId: string) {
    const latest = await this.repository.latest(userId);
    if (!latest) throw new NotFoundException({ error: { code: 'NOT_FOUND', message: 'Not found', details: [] } });
    return this.snapshot(latest);
  }

  async grant(userId: string, input: { version: string; autoSuggest: boolean; diagnostics: boolean }) {
    if (input.version !== CONSENT_VERSION) {
      throw err(ConflictException, 'CONSENT_VERSION_MISMATCH', 'Consent text has changed; reload and review it');
    }
    await this.repository.grant(userId, input);
    return this.get(userId);
  }

  async set(userId: string, purpose: ConsentPurpose, granted: boolean) {
    if (purpose === 'core') {
      if (granted) {
        throw new BadRequestException({ error: { code: 'VALIDATION_ERROR', message: 'Agree to core processing with PUT /v1/consents', details: [] } });
      }
      await this.repository.withdraw(userId);
    } else {
      const result = await this.repository.setOptional(userId, purpose as OptionalPurpose, granted);
      if (result === 'paused') throw consentWithdrawn();
      if (result === 'required') throw err(ConflictException, 'CONSENT_REQUIRED', 'Agree to the consent screen first');
    }
    return this.get(userId);
  }

  private snapshot(latest: Partial<Record<ConsentPurpose, ConsentRecord>>) {
    return {
      version: CONSENT_VERSION,
      status: consentStatus(latest.core),
      purposes: {
        core: view(latest.core),
        autoSuggest: view(latest.auto_suggest),
        diagnostics: view(latest.diagnostics),
      },
    };
  }
}
