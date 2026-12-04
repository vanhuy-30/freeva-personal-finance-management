import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  activeCaption,
  changeTime,
  chartBars,
  chartTicks,
  configChangeLine,
  newUsersCaption,
  overviewCsv,
  parseOverviewDays,
  transactionsCaption,
  type ChangeNames,
  type Overview,
} from "./overview_view.ts";

const names: ChangeNames = {
  valueName: () => "Mốc báo mặc định",
  valueText: (_key, value) => (value === null ? "70, 90" : (value as number[]).join(", ")),
  flagName: () => "Dự báo chi",
  flagAudience: (state) => (!state || !state.enabled ? "Tắt" : `${state.percentage}%`),
};

describe("WA-P7-E01 overview view", () => {
  it("reads the window, defaulting to 30 days", () => {
    assert.equal(parseOverviewDays("7"), 7);
    assert.equal(parseOverviewDays(["90"]), 90);
    assert.equal(parseOverviewDays("14"), 30);
    assert.equal(parseOverviewDays(undefined), 30);
  });

  it("writes the card captions like the board", () => {
    assert.deepEqual(newUsersCaption(1312), { text: "+1.312 so với tuần trước", tone: "success" });
    assert.equal(newUsersCaption(0).tone, "secondary");
    assert.equal(activeCaption(7906, 12480), "63% tổng người dùng");
    assert.equal(activeCaption(0, 0), "Chưa có người dùng");
    assert.deepEqual(transactionsCaption(18214, 17167), { text: "+6,1% so với hôm qua", tone: "success" });
    assert.deepEqual(transactionsCaption(97, 100), { text: "−3,0% so với hôm qua", tone: "danger" });
    assert.equal(transactionsCaption(5, 0).text, "Hôm qua chưa có");
    assert.equal(transactionsCaption(100, 100).text, "Bằng hôm qua");
  });

  it("scales bars, marks the last 7 days and today, spreads ticks", () => {
    const points = Array.from({ length: 30 }, (_, i) => ({ date: `2026-11-${String(i + 1).padStart(2, "0")}`, count: i === 29 ? 90 : i === 0 ? 0 : 45 }));
    const bars = chartBars(points);
    assert.equal(bars[29].height, 100);
    assert.equal(bars[1].height, 50);
    assert.equal(bars[0].height, 0);
    assert.equal(bars.filter((b) => b.recent).length, 7);
    assert.deepEqual(bars.map((b) => b.today).lastIndexOf(true), 29);
    assert.deepEqual(chartTicks(points), ["01/11", "08/11", "16/11", "23/11", "30/11"]);
    assert.deepEqual(chartBars([{ date: "2026-11-01", count: 0 }])[0].height, 0);
  });

  it("describes config changes with Vietnam times", () => {
    const now = new Date("2026-11-30T07:00:00Z");
    assert.equal(changeTime("2026-11-29T14:14:00Z", now), "Hôm qua 21:14");
    assert.equal(changeTime("2026-11-28T03:02:00Z", now), "28/11 10:02");
    assert.deepEqual(
      configChangeLine({ kind: "value", key: "k", before: [80, 100], after: [70, 90, 100], occurredAt: "2026-11-29T14:14:00Z" }, names, now),
      { title: "Đổi Mốc báo mặc định", detail: "80, 100 → 70, 90, 100. Hôm qua 21:14" },
    );
    assert.equal(configChangeLine({ kind: "value", key: "k", before: [80], after: null, occurredAt: "2026-11-29T14:14:00Z" }, names, now).title, "Đặt lại Mốc báo mặc định");
    assert.deepEqual(
      configChangeLine(
        { kind: "flag", key: "forecast", before: null, after: { enabled: true, percentage: 50, userIds: [] }, occurredAt: "2026-11-28T03:02:00Z" },
        names,
        now,
      ),
      { title: "Bật cờ Dự báo chi", detail: "Tắt → 50%. 28/11 10:02" },
    );
    const off = { enabled: true, percentage: 50, userIds: [] };
    assert.equal(configChangeLine({ kind: "flag", key: "f", before: off, after: { ...off, enabled: false }, occurredAt: "2026-11-28T03:02:00Z" }, names, now).title, "Tắt cờ Dự báo chi");
  });

  it("exports counts and the daily series", () => {
    const overview: Overview = {
      generatedAt: "2026-11-30T07:00:00.000Z",
      users: { total: 10, newLast7Days: 2, activeLast30Days: 5 },
      transactions: { today: 3, yesterday: 1 },
      newUsersPerDay: [{ date: "2026-11-30", count: 2 }],
      recentConfigChanges: [],
    };
    const csv = overviewCsv(overview);
    assert.ok(csv.startsWith("﻿"));
    assert.ok(csv.includes('"Tổng người dùng","10"'));
    assert.ok(csv.includes('"2026-11-30","2"'));
  });
});
