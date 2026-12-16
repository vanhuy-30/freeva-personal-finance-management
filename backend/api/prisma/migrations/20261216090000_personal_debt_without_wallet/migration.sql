-- A debt that existed before using the app, or a payment only recorded, moves no wallet.
ALTER TABLE "PersonalDebt" ALTER COLUMN "accountId" DROP NOT NULL;
ALTER TABLE "PersonalDebt" ALTER COLUMN "transactionClientId" DROP NOT NULL;
ALTER TABLE "PersonalDebtPayment" ALTER COLUMN "accountId" DROP NOT NULL;
ALTER TABLE "PersonalDebtPayment" ALTER COLUMN "transactionClientId" DROP NOT NULL;
