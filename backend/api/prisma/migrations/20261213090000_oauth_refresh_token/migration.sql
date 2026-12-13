-- BE-P6-004: Apple refresh token (encrypted) so account deletion can revoke it.
ALTER TABLE "OAuthIdentity" ADD COLUMN "refreshTokenEncrypted" TEXT;
ALTER TABLE "OAuthIdentity" ADD COLUMN "clientId" VARCHAR(255);
