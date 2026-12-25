import type { Prisma } from '@prisma/client';
import { localizePlan } from '../domain/category';

/** Puts the default categories in [locale]. The version moves so other devices refetch. */
export async function localizeDefaultCategories(tx: Prisma.TransactionClient, userId: string, locale: string) {
  const rows = await tx.category.findMany({ where: { userId }, select: { id: true, name: true, isSystem: true } });
  for (const { id, name } of localizePlan(rows, locale)) {
    await tx.category.update({ where: { id }, data: { name, version: { increment: 1 } } });
  }
}
