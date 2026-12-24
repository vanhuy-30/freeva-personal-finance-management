/** Below this many other expenses there is nothing to call an expense unusual against. */
const MIN_OTHERS = 3;

/**
 * An expense far above what is usual for its root category, the same test the insights use. A category
 * without enough months behind it is judged on this month alone: larger than all other expenses together.
 */
export function unusualIds(
  rows: { id: string; amountMinor: bigint; rootCategoryId: string | null; date: string; recurring: boolean; counts: boolean }[],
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
  const known = (row: { rootCategoryId: string | null }) => {
    const entry = row.rootCategoryId ? usual.get(row.rootCategoryId) : undefined;
    return entry && entry.months.size >= settings.minMonths ? entry : undefined;
  };
  const found = new Set<string>();
  const month = rows.filter(row => row.date >= current.from && row.date <= current.to && !row.recurring);
  for (const row of month) {
    const entry = known(row);
    if (!entry) continue;
    const average = entry.sum / entry.count;
    if (average > 0n && row.amountMinor * 100n >= average * BigInt(Math.round(settings.multiplier * 100))) found.add(row.id);
  }
  const rest = month.filter(row => row.counts && row.amountMinor > 0n && !found.has(row.id))
    .sort((a, b) => (a.amountMinor === b.amountMinor ? 0 : a.amountMinor > b.amountMinor ? -1 : 1));
  let others = rest.reduce((sum, row) => sum + row.amountMinor, 0n);
  for (const [i, row] of rest.entries()) {
    others -= row.amountMinor;
    if (rest.length - i - 1 < MIN_OTHERS || row.amountMinor <= others || known(row)) break;
    found.add(row.id);
  }
  return found;
}
