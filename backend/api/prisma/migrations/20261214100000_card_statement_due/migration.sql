-- Credit card: part of the starting debt that is a closed statement still to be paid.
-- Payments into the card since it was opened lower what is left to pay.
ALTER TABLE "FinancialAccount" ADD COLUMN "statementDueMinor" BIGINT;
