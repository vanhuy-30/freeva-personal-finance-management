-- BE-P6-005: notice emailed before a long-paused account is deleted.
ALTER TABLE "User" ADD COLUMN "pausedWarnedAt" TIMESTAMPTZ;
