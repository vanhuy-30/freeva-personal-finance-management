/** An expense far above what is usual for its root category, the same test the insights use. */
export function unusualIds(
  rows: { id: string; amountMinor: bigint; rootCategoryId: string | null; date: string; recurring: boolean }[],
  previous: { from: string; to: string }[],
  current: { from: string; to: string },
  settings: { multiplier: number; minMonths: number },
): Set<string> {
  const usual = new Map<string, { sum: bigint; count: bigint; months: Set<number> }>();
  for (const row of rows) {
    const month = previous.findIndex(p => row.date >= p.from && row.date <= p.to);
    if (month < 0 || row.amountMinor <= 0n || !row.rootCategoryId) continue;
    const entry = usual.get(row.rootCategoryId) ?? { sum: 0n, count: 0n, months: new Set<number>() };
    entry.sum += row.amountMinor;
    entry.count += 1n;
    entry.months.add(month);
    usual.set(row.rootCategoryId, entry);
  }
  const found = new Set<string>();
  for (const row of rows) {
    if (row.date < current.from || row.date > current.to || row.recurring || !row.rootCategoryId) continue;
    const entry = usual.get(row.rootCategoryId);
    if (!entry || entry.months.size < settings.minMonths) continue;
    const average = entry.sum / entry.count;
    if (average > 0n && row.amountMinor * 100n >= average * BigInt(Math.round(settings.multiplier * 100))) found.add(row.id);
  }
  return found;
}
