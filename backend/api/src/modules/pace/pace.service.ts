import { Inject, Injectable } from '@nestjs/common';
import { AppConfigReader } from '../app-config/app-config.reader';
import { AutoSuggestPolicy } from '../category-suggestions/auto-suggest.policy';
import { BUDGET_REPOSITORY, type BudgetRepository } from '../budgets/domain/budget.repository';
import { previousPeriod, resolvePeriod, todayInTimeZone } from '../reports/domain/report';
import { buildDues } from './domain/dues';
import { pace, type PaceSpend } from './domain/pace';
import { PACE_REPOSITORY, type LedgerRow, type PaceRepository } from './domain/pace.repository';
import { unusualIds } from './domain/unusual';

const money = (value: bigint | null) => (value === null ? null : value.toString());

@Injectable()
export class PaceService {
  constructor(
    @Inject(PACE_REPOSITORY) private readonly repository: PaceRepository,
    @Inject(BUDGET_REPOSITORY) private readonly budgets: BudgetRepository,
    private readonly config: AppConfigReader,
    private readonly policy: AutoSuggestPolicy,
  ) {}

  /** The pace of the fiscal month holding today, in the profile currency; known amounts only when forecasts are off for the user. */
  async current(userId: string, now = new Date()) {
    const profile = await this.repository.profile(userId);
    if (!profile) return null;
    const forecast = await this.policy.agreed(userId);
    const today = todayInTimeZone(profile.timezone, now);
    const month = resolvePeriod({ period: 'month', on: today }, profile, now);
    const previous: { from: string; to: string }[] = [];
    let cursor: { from: string; to: string } = month;
    // Past months only serve the forecast.
    const pastMonths = forecast ? await this.config.value('insights.outlierMonths') : 0;
    for (let i = 0; i < pastMonths; i += 1) {
      const before = previousPeriod({ ...month, ...cursor });
      previous.push(before);
      cursor = before;
    }
    const historyFrom = previous.length ? previous[previous.length - 1].from : month.from;
    const sources = await this.repository.sources(userId, profile.defaultCurrencyCode, historyFrom, today);
    const budget = await this.budgets.current(userId, { on: today });
    // A budget in another currency is not compared with these totals.
    const limit = budget.budget && budget.budget.currencyCode === profile.defaultCurrencyCode ? budget.budget.limitMinor : null;

    const byId = new Map(sources.categories.map(c => [c.id, c]));
    const root = (id: string | null) => {
      let category = id ? byId.get(id) : undefined;
      for (let guard = 0; category?.parentId && guard < 10; guard += 1) category = byId.get(category.parentId) ?? category;
      return category?.id ?? null;
    };
    const rows = sources.ledger.map(row => ({ ...row, rootCategoryId: root(row.categoryId) }));
    const unusual = unusualIds(rows, previous, { from: month.from, to: today }, {
      multiplier: await this.config.value('insights.outlierMultiplier'),
      minMonths: await this.config.value('insights.minMonths'),
    });
    const spends: PaceSpend[] = rows.map(row => ({
      date: row.date, amountMinor: row.amountMinor, rootCategoryId: row.rootCategoryId, counts: row.counts,
      recurring: row.recurring, unusual: unusual.has(row.id),
    }));
    const { dues, incomes } = buildDues({ today, to: month.to, rules: sources.rules, loans: sources.loans, cards: sources.cards });
    const result = pace({
      today, from: month.from, to: month.to, limitMinor: limit, walletMinor: sources.walletMinor, spends, dues, incomes,
      fastPercent: await this.config.value('pace.fastPercent'),
      overPercent: await this.config.value('pace.overPercent'),
      roundTo: profile.minorDigits === 0 ? 100_000n : 1n,
      forecast,
    });

    const excluded = [
      ...dues.filter(due => !due.counts && due.ruleId !== null).map(due => ({ name: due.name, amountMinor: due.amountMinor, date: due.date, ruleId: due.ruleId, categoryId: null })),
      ...sources.ledger.filter((row: LedgerRow) => !row.counts && row.date >= month.from && row.amountMinor > 0n)
        .map(row => ({ name: row.label ?? byId.get(row.categoryId ?? '')?.name ?? '', amountMinor: row.amountMinor, date: row.date, ruleId: null, categoryId: root(row.categoryId) })),
    ];
    const top = result.topCategoryId ? byId.get(result.topCategoryId) : undefined;
    return {
      currencyCode: profile.defaultCurrencyCode,
      period: { from: month.from, to: month.to, today },
      label: result.label,
      daysLeft: result.daysLeft,
      limitMinor: money(result.limitMinor),
      spentMinor: result.spentMinor.toString(),
      remainingMinor: money(result.remainingMinor),
      usedBps: result.usedBps,
      forecastMinor: result.forecastMinor.toString(),
      forecastBps: result.forecastBps,
      overPercent: result.overPercent,
      topCategory: top ? { id: top.id, name: top.name } : null,
      dailyRegularMinor: result.dailyRegularMinor.toString(),
      upcomingMinor: result.upcomingMinor.toString(),
      upcomingCountedMinor: result.upcomingCountedMinor.toString(),
      perDayMinor: money(result.perDayMinor),
      shortfallMinor: money(result.shortfallMinor),
      expectedShortfall: result.expectedShortfall && {
        on: result.expectedShortfall.on,
        amountMinor: result.expectedShortfall.amountMinor.toString(),
        duesMinor: result.expectedShortfall.duesMinor.toString(),
        incomeMinor: result.expectedShortfall.incomeMinor.toString(),
        dailyMinor: result.expectedShortfall.dailyMinor.toString(),
        days: result.expectedShortfall.days,
      },
      walletMinor: money(sources.walletMinor),
      incomeAheadMinor: incomes.reduce((sum, income) => sum + income.amountMinor, 0n).toString(),
      endMinor: money(result.endMinor),
      endLowMinor: money(result.endLowMinor),
      endHighMinor: money(result.endHighMinor),
      runsOutOn: result.runsOutOn,
      dues: dues.map(due => ({ date: due.date, amountMinor: due.amountMinor.toString(), kind: due.kind, name: due.name, ruleId: due.ruleId, cash: due.cash })),
      excluded: excluded.map(item => ({ ...item, amountMinor: item.amountMinor.toString() })),
    };
  }
}

export type PaceView = NonNullable<Awaited<ReturnType<PaceService['current']>>>;
