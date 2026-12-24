import { unusualIds } from './unusual';

type Row = Parameters<typeof unusualIds>[0][number];
const row = (id: string, amount: number, extra: Partial<Row> = {}): Row =>
  ({ id, amountMinor: BigInt(amount), rootCategoryId: 'food', date: '2026-11-05', recurring: false, counts: true, ...extra });
const previous = [{ from: '2026-10-01', to: '2026-10-31' }, { from: '2026-09-01', to: '2026-09-30' }];
const found = (rows: Row[]) =>
  [...unusualIds(rows, previous, { from: '2026-11-01', to: '2026-11-10' }, { multiplier: 2, minMonths: 2 })].sort();
const small = [row('a', 50_000), row('b', 60_000), row('c', 80_000)];

describe('unusualIds', () => {
  it('compares with the category when it has enough months', () => {
    const history = [row('h1', 100, { date: '2026-10-05' }), row('h2', 100, { date: '2026-09-05' })];
    expect(found([...history, row('x', 199)])).toEqual([]);
    expect(found([...history, row('x', 200)])).toEqual(['x']);
  });

  it('without history, sets aside an expense larger than all the others together', () => {
    expect(found([...small, row('sofa', 12_000_000, { rootCategoryId: 'home' })])).toEqual(['sofa']);
    expect(found([...small, row('meal', 190_000)])).toEqual([]);
    expect(found([...small, row('meal', 191_000)])).toEqual(['meal']);
  });

  it('finds a second one-off once the first is out', () => {
    const big = [row('laptop', 20_000_000), row('phone', 15_000_000)];
    expect(found([...small, ...big])).toEqual(['laptop', 'phone']);
  });

  it('says nothing with too few expenses to compare with', () => {
    expect(found([...small.slice(0, 2), row('sofa', 12_000_000)])).toEqual([]);
  });

  it('leaves alone what is usual for its category, bills, refunds and what does not count', () => {
    const history = [row('h1', 5_000_000, { date: '2026-10-05', rootCategoryId: 'rent' }), row('h2', 5_000_000, { date: '2026-09-05', rootCategoryId: 'rent' })];
    expect(found([...small, ...history, row('rent', 5_000_000, { rootCategoryId: 'rent' })])).toEqual([]);
    expect(found([...small, row('bill', 5_000_000, { recurring: true })])).toEqual([]);
    expect(found([...small, row('out', 5_000_000, { counts: false })])).toEqual([]);
    expect(found([row('a', 50_000), row('b', 60_000), row('back', -10_000), row('sofa', 12_000_000)])).toEqual([]);
  });
});
