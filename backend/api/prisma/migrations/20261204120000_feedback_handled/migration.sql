-- WA-P7-E01: staff mark feedback as handled from web admin; the list is read newest first.
ALTER TABLE "Feedback" ADD COLUMN "handledAt" TIMESTAMPTZ;
CREATE INDEX "Feedback_createdAt_idx" ON "Feedback"("createdAt");
