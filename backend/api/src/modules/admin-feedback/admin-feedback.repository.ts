import { Injectable, NotFoundException } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { FEEDBACK_KINDS } from '../feedback/domain/feedback';
import type { FeedbackQueryDto } from './admin-feedback.dto';

const ITEM = {
  id: true,
  kind: true,
  topic: true,
  message: true,
  allowReply: true,
  appVersion: true,
  createdAt: true,
  handledAt: true,
} satisfies Prisma.FeedbackSelect;

export function feedbackNotFound() {
  return new NotFoundException({ error: { code: 'FEEDBACK_NOT_FOUND', message: 'Feedback not found' } });
}

/**
 * WA-P7-E01: staff read what users sent from Góp ý. The list carries no email or user id;
 * the reply email shows only in the detail, only when the user asked for a reply, and that read is audited.
 */
@Injectable()
export class AdminFeedbackRepository {
  constructor(private readonly prisma: PrismaService) {}

  async list(query: FeedbackQueryDto) {
    const scope: Prisma.FeedbackWhereInput = {
      ...(query.topic ? { topic: query.topic } : {}),
      ...(query.status === 'open' ? { handledAt: null } : query.status === 'handled' ? { handledAt: { not: null } } : {}),
    };
    const where: Prisma.FeedbackWhereInput = { ...scope, ...(query.kind ? { kind: query.kind } : {}) };
    const [total, byKind, items] = await this.prisma.$transaction([
      this.prisma.feedback.count({ where }),
      this.prisma.feedback.groupBy({ by: ['kind'], where: scope, _count: { _all: true }, orderBy: { kind: 'asc' } }),
      this.prisma.feedback.findMany({
        where,
        orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
        skip: (query.page - 1) * query.pageSize,
        take: query.pageSize,
        select: ITEM,
      }),
    ]);
    // Tab counts ("Tất cả 46 · Lỗi 9 …") follow topic and status, not the selected kind.
    const counts: Record<string, number> = { all: 0, ...Object.fromEntries(FEEDBACK_KINDS.map((kind) => [kind, 0])) };
    for (const row of byKind) {
      const n = (row._count as { _all: number })._all;
      counts[row.kind] = n;
      counts.all += n;
    }
    return { total, counts, page: query.page, pageSize: query.pageSize, items };
  }

  /** One item; replyEmail only when allowReply, and then the read is audited in the same transaction. */
  detail(staffActorId: string, id: string) {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.feedback.findUnique({ where: { id }, select: { ...ITEM, user: { select: { email: true } } } });
      if (!row) throw feedbackNotFound();
      const { user, ...item } = row;
      if (!item.allowReply) return { ...item, replyEmail: null };
      await record(tx, staffActorId, 'staff.feedback_view', id);
      return { ...item, replyEmail: user.email };
    });
  }

  /** Marks handled (keeps the first time) or back to not handled; audited with the change. */
  setHandled(staffActorId: string, id: string, handled: boolean) {
    return this.prisma.$transaction(async (tx) => {
      const exists = await tx.feedback.count({ where: { id } });
      if (!exists) throw feedbackNotFound();
      if (handled) await tx.feedback.updateMany({ where: { id, handledAt: null }, data: { handledAt: new Date() } });
      else await tx.feedback.update({ where: { id }, data: { handledAt: null } });
      await record(tx, staffActorId, handled ? 'staff.feedback_handle' : 'staff.feedback_reopen', id);
      return tx.feedback.findUniqueOrThrow({ where: { id }, select: ITEM });
    });
  }
}

function record(tx: Prisma.TransactionClient, staffActorId: string, action: string, feedbackId: string) {
  return tx.auditEvent.create({
    data: { actorType: 'staff', actorId: staffActorId, action, targetType: 'feedback', targetId: feedbackId, outcome: 'success' },
  });
}
