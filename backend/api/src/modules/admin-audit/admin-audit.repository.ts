import { Injectable } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { AuditEventQueryDto } from './admin-audit.dto';

const DAY_MS = 86_400_000;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** WA-P7-E01: reads the append-only audit table for staff. Ids and action names only. */
@Injectable()
export class AdminAuditRepository {
  constructor(private readonly prisma: PrismaService) {}

  async list(query: AuditEventQueryDto, now = new Date()) {
    const where: Prisma.AuditEventWhereInput = {
      occurredAt: { gte: new Date(now.getTime() - query.days * DAY_MS) },
      ...(query.actorType ? { actorType: query.actorType } : {}),
      ...(query.action ? { action: query.action } : {}),
      ...search(query.q),
    };
    const [total, items] = await this.prisma.$transaction([
      this.prisma.auditEvent.count({ where }),
      this.prisma.auditEvent.findMany({
        where,
        orderBy: [{ occurredAt: 'desc' }, { id: 'desc' }],
        skip: (query.page - 1) * query.pageSize,
        take: query.pageSize,
        select: {
          id: true,
          occurredAt: true,
          actorType: true,
          actorId: true,
          action: true,
          targetType: true,
          targetId: true,
          outcome: true,
        },
      }),
    ]);
    return { total, page: query.page, pageSize: query.pageSize, items };
  }
}

function search(q: string | undefined): Prisma.AuditEventWhereInput {
  const text = q?.trim().toLowerCase();
  if (!text) return {};
  if (UUID.test(text)) return { OR: [{ actorId: text }, { targetId: text }] };
  return { action: { contains: text } };
}
