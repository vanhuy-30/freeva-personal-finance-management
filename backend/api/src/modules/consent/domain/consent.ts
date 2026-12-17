/** BE-P6-005: what the person agreed to, per purpose. Wording on screen: docs/legal/privacy-policy.md §3. */
export const CONSENT_VERSION = '2027-01';

export const CONSENT_PURPOSES = ['core', 'auto_suggest', 'diagnostics'] as const;
export type ConsentPurpose = (typeof CONSENT_PURPOSES)[number];
/** Purposes with a switch of their own; `core` is only given with the first agreement and withdrawn as a whole. */
export const OPTIONAL_PURPOSES = ['auto_suggest', 'diagnostics'] as const;
export type OptionalPurpose = (typeof OPTIONAL_PURPOSES)[number];
export type ConsentSource = 'first' | 'settings' | 'reconsent';

/** `required`: ask on the consent screen. `active`: agreed to this version. `paused`: core consent withdrawn. */
export type ConsentStatus = 'required' | 'active' | 'paused';

export interface ConsentRecord {
  purpose: ConsentPurpose;
  granted: boolean;
  version: string;
  source: ConsentSource;
  createdAt: Date;
}

export const CONSENT_REPOSITORY = Symbol('CONSENT_REPOSITORY');

export interface ConsentRepository {
  /** Latest record per purpose, or null when there is no such user. */
  latest(userId: string): Promise<Partial<Record<ConsentPurpose, ConsentRecord>> | null>;
  /** First agreement or agreeing again: core granted, both optional purposes as given, pause lifted. */
  grant(userId: string, input: { autoSuggest: boolean; diagnostics: boolean }): Promise<void>;
  /** One optional switch. Only while `active`; returns why not otherwise. */
  setOptional(userId: string, purpose: OptionalPurpose, granted: boolean): Promise<'ok' | 'paused' | 'required'>;
  /** Withdraw core: pauses processing, switches both optional purposes off, drops push tokens. Keeps the data. */
  withdraw(userId: string): Promise<void>;
}

export function consentStatus(core: ConsentRecord | undefined): ConsentStatus {
  if (!core) return 'required';
  if (!core.granted) return 'paused';
  return core.version === CONSENT_VERSION ? 'active' : 'required';
}
