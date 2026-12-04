import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../infrastructure/prisma/prisma.service';
import type {
  AuditEventRepository,
  LookupCriterion,
  RecentLookup,
  StaffUserLookupAudit,
} from '../domain/audit-event.repository';

const TARGET_TYPE: Record<LookupCriterion, string> = {
  email: 'user_email',
  user_id: 'user_id',
};

@Injectable()
export class PrismaAuditEventRepository implements AuditEventRepository {
  constructor(private readonly prisma: PrismaService) {}

  async recordStaffUserLookup(event: StaffUserLookupAudit): Promise<void> {
    await this.prisma.auditEvent.create({
      data: {
        actorType: 'staff',
        actorId: event.actorId,
        action: 'staff.user_lookup',
        targetType: TARGET_TYPE[event.by],
        targetId: event.targetId,
        outcome: event.outcome,
      },
    });
  }

  async recentLookups(actorId: string, limit: number): Promise<RecentLookup[]> {
    const rows = await this.prisma.auditEvent.findMany({
      where: { actorType: 'staff', actorId, action: 'staff.user_lookup' },
      orderBy: [{ occurredAt: 'desc' }, { id: 'desc' }],
      take: limit,
      select: { occurredAt: true, targetType: true, outcome: true },
    });
    return rows.map((row) => ({
      occurredAt: row.occurredAt,
      by:
        row.targetType === 'user_email'
          ? 'email'
          : row.targetType === 'user_id'
            ? 'user_id'
            : null,
      found: row.outcome === 'success',
    }));
  }
}
