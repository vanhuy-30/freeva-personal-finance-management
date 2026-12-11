-- BE-P6-003: onboarding asks for the account currency. Seed the currencies it offers, with the order the list
-- shows them in, and keep the currency of the declared income band next to the band.
ALTER TABLE "Currency" ADD COLUMN "sortOrder" INTEGER NOT NULL DEFAULT 100;

INSERT INTO "Currency" ("code", "minorDigits", "name", "symbol", "sortOrder") VALUES
  ('VND', 0, 'Vietnamese dong', '₫', 1),
  ('USD', 2, 'US dollar', '$', 2),
  ('EUR', 2, 'Euro', '€', 3),
  ('JPY', 0, 'Japanese yen', '¥', 4),
  ('KRW', 0, 'South Korean won', '₩', 5),
  ('CNY', 2, 'Chinese yuan', 'CN¥', 6),
  ('SGD', 2, 'Singapore dollar', 'S$', 7),
  ('THB', 2, 'Thai baht', '฿', 8)
ON CONFLICT ("code") DO UPDATE SET
  "symbol" = COALESCE("Currency"."symbol", EXCLUDED."symbol"),
  "sortOrder" = EXCLUDED."sortOrder";

ALTER TABLE "User" ADD COLUMN "declaredIncomeCurrencyCode" CHAR(3);
ALTER TABLE "User" ADD CONSTRAINT "User_declaredIncomeCurrencyCode_fkey"
  FOREIGN KEY ("declaredIncomeCurrencyCode") REFERENCES "Currency"("code") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Bands declared before this change were in the profile currency.
UPDATE "User" SET "declaredIncomeCurrencyCode" = "defaultCurrencyCode" WHERE "declaredIncomeMinMinor" IS NOT NULL;

ALTER TABLE "User" ADD CONSTRAINT "User_declaredIncome_currency" CHECK (
  ("declaredIncomeMinMinor" IS NULL) = ("declaredIncomeCurrencyCode" IS NULL)
);
