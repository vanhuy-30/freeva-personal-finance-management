import { IsBoolean, IsIn, IsString, MaxLength } from 'class-validator';
import { OPTIONAL_PURPOSES } from './domain/consent';

/** First agreement, or agreeing again after a new version or a pause. */
export class GrantConsentDto {
  /** The version the person saw; must be the one the server asks for (GET /consents). */
  @IsString()
  @MaxLength(20)
  version!: string;

  @IsBoolean()
  autoSuggest!: boolean;

  @IsBoolean()
  diagnostics!: boolean;
}

export class PurposeParamDto {
  @IsIn(['core', ...OPTIONAL_PURPOSES])
  purpose!: 'core' | (typeof OPTIONAL_PURPOSES)[number];
}

export class SetConsentDto {
  @IsBoolean()
  granted!: boolean;
}
