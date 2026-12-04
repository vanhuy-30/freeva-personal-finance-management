-- BE-P7-E03: web admin is signed in to with one email + password account instead of the shared
-- STAFF_AUTH_TOKEN / STAFF_ACTOR_ID. The account is set with `pnpm --filter @freeva/api staff:account`.
CREATE TABLE "StaffAccount" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "email" VARCHAR(254) NOT NULL,
  "passwordHash" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "StaffAccount_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "StaffAccount_email_normalized_check" CHECK ("email" = lower(btrim("email")) AND "email" <> '')
);
CREATE UNIQUE INDEX "StaffAccount_email_key" ON "StaffAccount"("email");

-- Sessions: only the SHA-256 of the token; 8 hours; deleted on sign-out or password reset.
CREATE TABLE "StaffSession" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "staffId" UUID NOT NULL,
  "tokenHash" CHAR(64) NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "expiresAt" TIMESTAMPTZ NOT NULL,
  CONSTRAINT "StaffSession_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "StaffSession_staffId_fkey" FOREIGN KEY ("staffId") REFERENCES "StaffAccount"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "StaffSession_tokenHash_key" ON "StaffSession"("tokenHash");
CREATE INDEX "StaffSession_staffId_createdAt_idx" ON "StaffSession"("staffId", "createdAt");
CREATE INDEX "StaffSession_expiresAt_idx" ON "StaffSession"("expiresAt");
