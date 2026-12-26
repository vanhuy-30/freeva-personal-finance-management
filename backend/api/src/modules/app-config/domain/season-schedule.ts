/** MOB-P6-027: when the app wears its holiday look. Dates are the phone's local days, both ends included. */

export const SEASON_KEYS = ['new_year', 'tet', 'reunification', 'national', 'mid_autumn', 'christmas'] as const;

/** `"from to main day: season"`. Lunar dates are written out; add the next years here or on web admin. */
export const DEFAULT_SEASON_SCHEDULE: readonly string[] = [
  '2026-12-30 2027-01-05 2027-01-01: new_year',
  '2027-01-27 2027-02-15 2027-02-06: tet',
  '2027-04-26 2027-05-03 2027-04-30: reunification',
  '2027-08-28 2027-09-04 2027-09-02: national',
  '2027-09-08 2027-09-16 2027-09-15: mid_autumn',
  '2027-12-15 2027-12-26 2027-12-25: christmas',
  '2027-12-30 2028-01-05 2028-01-01: new_year',
  '2028-01-16 2028-02-04 2028-01-26: tet',
];

const ROW = /^(\d{4}-\d{2}-\d{2}) (\d{4}-\d{2}-\d{2}) (\d{4}-\d{2}-\d{2}): /;

function isDay(text: string): boolean {
  const date = new Date(`${text}T00:00:00Z`);
  return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === text;
}

/** Why the schedule cannot be saved, or null when every row is a real, separate period. */
export function checkSeasonSchedule(rows: readonly string[]): string | null {
  const periods: { row: string; from: string; to: string }[] = [];
  for (const row of rows) {
    const [, from, to, main] = ROW.exec(row) ?? [];
    if (!from || ![from, to, main].every(isDay)) {
      return `season.schedule: "${row}" must look like "2027-01-27 2027-02-15 2027-02-06: tet"`;
    }
    if (from > main || main > to) return `season.schedule: "${row}" must run from the first day, through the main day, to the last day`;
    periods.push({ row, from, to });
  }
  periods.sort((a, b) => (a.from < b.from ? -1 : 1));
  for (let i = 1; i < periods.length; i += 1) {
    if (periods[i].from <= periods[i - 1].to) return `season.schedule: "${periods[i].row}" overlaps "${periods[i - 1].row}"`;
  }
  return null;
}
