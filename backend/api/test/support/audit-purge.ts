import type { Prisma, PrismaClient } from '@prisma/client';

/**
 * AuditEvent is append-only (WA-P7-E01). Integration tests clean their own
 * fixture rows by turning on the transaction-local switch the trigger allows.
 */
export async function purgeAuditEvents(
  prisma: PrismaClient,
  where?: Prisma.AuditEventWhereInput,
): Promise<void> {
  await prisma.$transaction([
    prisma.$queryRaw`SELECT set_config('freeva.audit_purge', 'on', true)`,
    prisma.auditEvent.deleteMany({ where }),
  ]);
}
