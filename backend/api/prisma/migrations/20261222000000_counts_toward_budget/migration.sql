-- MOB-P6-015: bills and recurring expenses can be left out of the budget. Deploy before the app.
ALTER TABLE "RecurringRule" ADD COLUMN "countsTowardBudget" BOOLEAN NOT NULL DEFAULT true;
ALTER TABLE "Transaction" ADD COLUMN "countsTowardBudget" BOOLEAN NOT NULL DEFAULT true;
-- One-off items do not count by default; transactions already posted stay counted.
UPDATE "RecurringRule" SET "countsTowardBudget" = false WHERE "type" = 'expense' AND "endDate" = "startDate";
