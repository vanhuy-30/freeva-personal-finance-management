import { createHash } from 'node:crypto';
import type { PrismaService } from '../../src/infrastructure/prisma/prisma.service';

/**
 * BE-P7-E03: a staff account with id `staffId` and a live session for `token` (64 hex), so admin
 * specs can call the API as that staff member. Remove with `removeStaff` (sessions cascade).
 */
export async function seedStaffSession(prisma: PrismaService, staffId: string, token: string): Promise<void> {
  await prisma.staffAccount.create({
    data: { id: staffId, email: `staff-${staffId}@example.test`, passwordHash: 'not-a-real-hash' },
  });
  await prisma.staffSession.create({
    data: {
      staffId,
      tokenHash: createHash('sha256').update(token).digest('hex'),
      expiresAt: new Date(Date.now() + 3_600_000),
    },
  });
}

export async function removeStaff(prisma: PrismaService | undefined, staffId: string): Promise<void> {
  await prisma?.staffAccount.deleteMany({ where: { id: staffId } });
}
