import { OAuthService } from './oauth.service';
import { OAUTH_REPOSITORY, OAUTH_VERIFIER } from './domain/oauth';
import { OidcVerifier } from './infrastructure/oidc-verifier';
import { PrismaOAuthRepository } from './infrastructure/prisma-oauth.repository';
import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AppConfigCoreModule } from '../app-config/app-config-core.module';
import { MailModule } from '../mail/mail.module';
import { AUTH_REPOSITORY } from './domain/auth.repository';
import { AuthController, SessionsController } from './auth.controller';
import { APP_LINK_SETTINGS, readAppLinkSettings } from './auth-link';
import { AuthLinkController } from './auth-link.controller';
import { AuthService } from './auth.service';
import { AuthGuard } from './auth.guard';
import { AuthRateLimitGuard } from './auth-rate-limit.guard';
import { AppleTokens } from './infrastructure/apple-tokens';
import { GoogleTokens } from './infrastructure/google-tokens';
import { AuthCrypto } from './infrastructure/auth-crypto';
import { PrismaAuthRepository } from './infrastructure/prisma-auth.repository';
import { AuthMailWorker } from './infrastructure/auth-mail.worker';

@Module({
  imports: [MailModule, AppConfigCoreModule],
  controllers: [AuthController, SessionsController, AuthLinkController],
  providers: [
    AuthService,
    OAuthService,
    { provide: OAUTH_REPOSITORY, useClass: PrismaOAuthRepository },
    { provide: OAUTH_VERIFIER, useClass: OidcVerifier },
    AuthGuard,
    AuthRateLimitGuard,
    AuthCrypto,
    AppleTokens,
    GoogleTokens,
    AuthMailWorker,
    {
      provide: APP_LINK_SETTINGS,
      inject: [ConfigService],
      useFactory: readAppLinkSettings,
    },
    { provide: AUTH_REPOSITORY, useClass: PrismaAuthRepository },
  ],
  // AccountModule reuses the rate limit and token hashing for web deletion (BE-P2-102).
  // OAuthService: deletion revokes the Apple token (BE-P6-004).
  exports: [AuthGuard, AuthService, AuthRateLimitGuard, AuthCrypto, AUTH_REPOSITORY, OAuthService],
})
export class AuthModule {}
