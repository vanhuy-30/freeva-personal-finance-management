import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  byGroup,
  chartPaths,
  dailyRates,
  parseRangeDays,
  rateDelta,
  ratePercent,
  sourceRate,
  statsRanges,
  type SuggestionStats,
} from "./suggestion_stats.ts";

const stats: SuggestionStats = {
  from: "2026-11-28",
  to: "2026-11-30",
  accepted: 15,
  corrected: 5,
  acceptRatePercent: 75,
  rows: [
    { day: "2026-11-28", surface: "entry", source: "remembered", accepted: 9, corrected: 1 },
    { day: "2026-11-28", surface: "import", source: "common", accepted: 1, corrected: 3 },
    { day: "2026-11-30", surface: "entry", source: "common", accepted: 5, corrected: 1 },
  ],
};

describe("WA-P2-105 suggestion stats", () => {
  it("reads the range from the URL and builds UTC windows", () => {
    assert.equal(parseRangeDays("30"), 30);
    assert.equal(parseRangeDays("5"), 14);
    assert.equal(parseRangeDays(undefined), 14);
    assert.deepEqual(statsRanges(14, new Date("2026-11-30T20:00:00Z")), {
      current: { from: "2026-11-17", to: "2026-11-30" },
      previous: { from: "2026-11-03", to: "2026-11-16" },
    });
  });

  it("groups by surface and source in board order", () => {
    assert.deepEqual(byGroup(stats), [
      { surface: "entry", source: "remembered", shown: 10, acceptPercent: 90, correctPercent: 10 },
      { surface: "entry", source: "common", shown: 6, acceptPercent: 83, correctPercent: 17 },
      { surface: "import", source: "common", shown: 4, acceptPercent: 25, correctPercent: 75 },
    ]);
    assert.equal(sourceRate(stats, "remembered"), 90);
    assert.equal(sourceRate(stats, "history"), null);
    assert.equal(ratePercent(0, 0), null);
  });

  it("fills every day and breaks the line on empty days", () => {
    const days = dailyRates(stats);
    assert.deepEqual(days, [
      { day: "2026-11-28", rate: 71 },
      { day: "2026-11-29", rate: null },
      { day: "2026-11-30", rate: 83 },
    ]);
    const paths = chartPaths(days);
    // low = 60: 71% → 95 - 11/40*85, 83% → 95 - 23/40*85
    assert.equal(paths.line, "M 0 71.6 L 0.1 71.6 M 520 46.1 L 520.1 46.1");
    assert.equal(paths.area, "");
    // low = 40: 50% → 95 - 10/60*85 ≈ 80.8, 100% → 10
    assert.deepEqual(chartPaths([{ rate: 50 }, { rate: 100 }]), { line: "M 0 80.8 L 520 10", area: "M 0 80.8 L 520 10 L 520 100 L 0 100 Z" });
  });

  it("compares with the previous window", () => {
    assert.deepEqual(rateDelta(86, 83), { text: "+3 điểm so với kỳ trước", tone: "success" });
    assert.deepEqual(rateDelta(80, 83), { text: "−3 điểm so với kỳ trước", tone: "danger" });
    assert.deepEqual(rateDelta(80, 80), { text: "Bằng kỳ trước", tone: "secondary" });
    assert.deepEqual(rateDelta(80, null), { text: "Chưa có kỳ trước để so", tone: "secondary" });
  });
});
