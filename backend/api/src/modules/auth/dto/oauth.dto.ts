import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsIn,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  MinLength,
  ValidateNested,
} from 'class-validator';
import { SessionDeviceDto } from './auth.dto';
import type { OAuthProvider } from '../domain/oauth';

export class OAuthChallengeDto {
  @IsIn(['google', 'apple'])
  provider!: OAuthProvider;
}

export class OAuthLoginDto extends OAuthChallengeDto {
  @IsString()
  @Matches(/^[a-f0-9]{64}$/)
  challengeToken!: string;

  @IsString()
  @MinLength(1)
  @MaxLength(16384)
  idToken!: string;

  /** Set when the person saw the terms note (Tạo tài khoản). A first
   *  sign-in without it creates nothing and answers OAUTH_TERMS_REQUIRED. */
  @IsOptional()
  @IsBoolean()
  termsAccepted?: boolean;

  @IsOptional()
  @ValidateNested()
  @Type(() => SessionDeviceDto)
  device?: SessionDeviceDto;

  /** Apple only: the one-time code from the sign-in sheet (BE-P6-004). */
  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(1024)
  authorizationCode?: string;
}
