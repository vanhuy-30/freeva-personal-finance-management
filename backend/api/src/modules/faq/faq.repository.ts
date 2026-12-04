import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { PublicFaqQueryDto, SaveFaqItemDto } from './faq.dto';

const ITEM = {
  id: true,
  questionVi: true,
  answerVi: true,
  questionEn: true,
  answerEn: true,
  showInApp: true,
  showOnSupport: true,
  showOnHome: true,
  published: true,
  sortOrder: true,
  updatedAt: true,
} satisfies Prisma.FaqItemSelect;

const PLACEMENT_COLUMN = { app: 'showInApp', web_support: 'showOnSupport', web_home: 'showOnHome' } as const;

export function faqNotFound() {
  return new NotFoundException({ error: { code: 'FAQ_NOT_FOUND', message: 'FAQ item not found' } });
}

/** WA-P7-E01: FAQ for the app and the web (published only) and for staff on Nội dung (everything). */
@Injectable()
export class FaqRepository {
  constructor(private readonly prisma: PrismaService) {}

  /** Published items for one place, in one language; missing English falls back to Vietnamese. */
  async published(query: PublicFaqQueryDto) {
    const rows = await this.prisma.faqItem.findMany({
      where: { published: true, [PLACEMENT_COLUMN[query.placement]]: true },
      orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }],
      select: { id: true, questionVi: true, answerVi: true, questionEn: true, answerEn: true },
    });
    const en = query.locale === 'en';
    return {
      items: rows.map((row) => ({
        id: row.id,
        question: (en && row.questionEn) || row.questionVi,
        answer: (en && row.answerEn) || row.answerVi,
      })),
    };
  }

  async list() {
    return { items: await this.prisma.faqItem.findMany({ orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }], select: ITEM }) };
  }

  create(staffActorId: string, input: SaveFaqItemDto) {
    return this.prisma.$transaction(async (tx) => {
      const last = await tx.faqItem.aggregate({ _max: { sortOrder: true } });
      const item = await tx.faqItem.create({ data: { ...input, sortOrder: (last._max.sortOrder ?? 0) + 1 }, select: ITEM });
      await record(tx, staffActorId, 'staff.faq_create', item.id);
      return item;
    });
  }

  update(staffActorId: string, id: string, input: SaveFaqItemDto) {
    return this.prisma.$transaction(async (tx) => {
      const found = await tx.faqItem.updateMany({ where: { id }, data: input });
      if (found.count === 0) throw faqNotFound();
      await record(tx, staffActorId, 'staff.faq_update', id);
      return tx.faqItem.findUniqueOrThrow({ where: { id }, select: ITEM });
    });
  }

  remove(staffActorId: string, id: string) {
    return this.prisma.$transaction(async (tx) => {
      const gone = await tx.faqItem.deleteMany({ where: { id } });
      if (gone.count === 0) throw faqNotFound();
      await record(tx, staffActorId, 'staff.faq_delete', id);
    });
  }

  /** New order for the whole list; the ids must be exactly the items that exist. */
  reorder(staffActorId: string, ids: string[]) {
    return this.prisma.$transaction(async (tx) => {
      // Serialise reorders with each other and with create's max(sortOrder).
      await tx.$executeRaw`LOCK TABLE "FaqItem" IN SHARE ROW EXCLUSIVE MODE`;
      const existing = await tx.faqItem.findMany({ select: { id: true } });
      const wanted = new Set(ids.map((id) => id.toLowerCase()));
      if (existing.length !== wanted.size || existing.some((row) => !wanted.has(row.id))) {
        throw new BadRequestException({ error: { code: 'FAQ_ORDER_MISMATCH', message: 'ids must list every FAQ item once' } });
      }
      for (const [index, id] of [...wanted].entries()) {
        await tx.faqItem.update({ where: { id }, data: { sortOrder: index + 1 } });
      }
      await tx.auditEvent.create({
        data: { actorType: 'staff', actorId: staffActorId, action: 'staff.faq_reorder', targetType: 'faq', outcome: 'success' },
      });
      return { items: await tx.faqItem.findMany({ orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }], select: ITEM }) };
    });
  }
}

function record(tx: Prisma.TransactionClient, staffActorId: string, action: string, faqId: string) {
  return tx.auditEvent.create({
    data: { actorType: 'staff', actorId: staffActorId, action, targetType: 'faq', targetId: faqId, outcome: 'success' },
  });
}
