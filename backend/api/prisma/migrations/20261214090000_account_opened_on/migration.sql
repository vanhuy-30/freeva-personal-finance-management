-- The day a wallet started to be tracked. initialBalanceMinor is its balance
-- from that day on; transactions dated before it are history (reports) and do
-- not move the balance. Existing wallets keep every transaction they have.
ALTER TABLE "FinancialAccount" ADD COLUMN "openedOn" DATE;

UPDATE "FinancialAccount" a
SET "openedOn" = LEAST(
  (a."createdAt" AT TIME ZONE 'Asia/Ho_Chi_Minh')::date,
  COALESCE((SELECT MIN(t."occurredOn") FROM "Transaction" t WHERE t."accountId" = a.id), 'infinity'::date)
);

ALTER TABLE "FinancialAccount" ALTER COLUMN "openedOn" SET NOT NULL;
-- Rows inserted without a day (tests, imports) count every transaction.
ALTER TABLE "FinancialAccount" ALTER COLUMN "openedOn" SET DEFAULT '1970-01-01';
