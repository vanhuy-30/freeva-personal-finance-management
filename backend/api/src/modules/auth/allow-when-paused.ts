import { SetMetadata } from '@nestjs/common';

export const ALLOW_WHEN_PAUSED = 'allowWhenPaused';

/**
 * BE-P6-005: a person who withdrew consent for core processing gets 403 CONSENT_WITHDRAWN on every
 * authenticated route except those marked with this (consent, export, delete account, sign-out, config).
 */
export const AllowWhenPaused = () => SetMetadata(ALLOW_WHEN_PAUSED, true);
