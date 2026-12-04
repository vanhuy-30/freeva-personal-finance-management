import { vnDayStart } from './admin-overview.repository';

describe('WA-P7-E01 vnDayStart', () => {
  it('returns midnight in Vietnam (17:00 UTC the day before)', () => {
    expect(vnDayStart(new Date('2026-11-30T16:59:59Z')).toISOString()).toBe('2026-11-29T17:00:00.000Z');
    expect(vnDayStart(new Date('2026-11-30T17:00:00Z')).toISOString()).toBe('2026-11-30T17:00:00.000Z');
    expect(vnDayStart(new Date('2026-12-01T03:00:00Z')).toISOString()).toBe('2026-11-30T17:00:00.000Z');
  });
});
