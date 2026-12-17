-- BE-P6-005: consent per purpose (append-only) and the pause flag for withdrawn core consent.
CREATE TYPE "ConsentPurpose" AS ENUM ('core', 'auto_suggest', 'diagnostics');
CREATE TYPE "ConsentSource" AS ENUM ('first', 'settings', 'reconsent');

ALTER TABLE "User" ADD COLUMN "consentPausedAt" TIMESTAMPTZ;

CREATE TABLE "UserConsent" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "purpose" "ConsentPurpose" NOT NULL,
    "granted" BOOLEAN NOT NULL,
    "version" VARCHAR(20) NOT NULL,
    "source" "ConsentSource" NOT NULL,
    "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "UserConsent_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "UserConsent_userId_purpose_createdAt_idx" ON "UserConsent"("userId", "purpose", "createdAt");

ALTER TABLE "UserConsent" ADD CONSTRAINT "UserConsent_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
