"use client";

import { useEffect, useState, useTransition, type CSSProperties, type ReactNode } from "react";
import { relativeDay, formatDateTime } from "../../../lib/format";
import { IconPencil, IconSearch, IconX } from "../../icons";
import { CardTitle, Chip, PageHeader } from "../../ui";
import {
  resetConfigValue,
  saveConfigValue,
  saveFlag,
  type AdminAppConfig,
  type AdminConfigEntry,
  type AdminFlag,
  type AdminResult,
  type LastChange,
} from "./app_config_actions";
import {
  configGroup,
  configLabel,
  describeLimits,
  describeValue,
  flagAudience,
  parseConfigInput,
  parseFlagInput,
  plainDescription,
  sameValue,
  shortValue,
  toInputText,
  type ConfigValue,
  type FlagInput,
} from "./app_config_format";

// WA-P5-001 behaviour, WA-P2-105 look: boards AdConfig.dc.html (tabs, grouped table, flags card)
// and AdConfigEdit.dc.html (edit popup with "Hiện tại" / "Sau khi lưu" before saving).

const GROUP_LABELS: Record<string, string> = {
  budget: "Ngân sách",
  forecast: "Dự báo số dư",
  installment: "Trả góp thẻ",
  recurring: "Định kỳ",
  creditCard: "Thẻ tín dụng",
  debt: "Cho mượn / đi mượn",
  onboarding: "Onboarding",
  notification: "Thông báo",
  netWorth: "Tài sản ròng",
  investment: "Đầu tư",
  report: "Báo cáo",
  home: "Tổng quan",
  goal: "Mục tiêu",
  security: "Bảo mật",
  password: "Mật khẩu",
  profile: "Hồ sơ",
  import: "Nhập CSV",
  export: "Xuất CSV",
  transaction: "Giao dịch",
  limit: "Giới hạn cố định",
  categorySuggest: "Gợi ý danh mục",
  insights: "Điều đáng chú ý",
  spendForecast: "Dự báo chi",
  goalForecast: "Dự báo mục tiêu",
};

/** Short names and captions drawn on the board for the flags that exist today. */
const FLAG_LABELS: Record<string, { name: string; caption: string }> = {
  category_suggest: { name: "Gợi ý danh mục", caption: "Khi ghi chi và nhập CSV" },
  insights: { name: "Điều đáng chú ý", caption: "Thẻ trên Tổng quan và màn Phân tích" },
  forecast: { name: "Dự báo chi", caption: "Dự báo cuối tháng, ngày đạt mục tiêu" },
  google_sign_in: { name: "Đăng nhập Google", caption: "Đang hiện “Sắp có” trên app" },
  apple_sign_in: { name: "Đăng nhập Apple", caption: "Đang hiện “Sắp có” trên app" },
  profile_edit: { name: "Sửa hồ sơ", caption: "Đổi email ở màn Hồ sơ" },
};

function flagLabel(flag: AdminFlag) {
  return FLAG_LABELS[flag.key] ?? { name: plainDescription(flag.description), caption: flag.key };
}

type Tab = "values" | "flags" | "limits";
type Editing = { kind: "config"; key: string } | { kind: "flag"; key: string } | null;

export function AppConfigPanel({ title, subtitle, initial }: { title: string; subtitle: string; initial: AdminAppConfig }) {
  const [data, setData] = useState(initial);
  const [tab, setTab] = useState<Tab>("values");
  const [query, setQuery] = useState("");
  const [editing, setEditing] = useState<Editing>(null);

  const q = query.trim().toLowerCase();
  const matches = (key: string, description: string) =>
    !q || key.toLowerCase().includes(q) || description.toLowerCase().includes(q);

  const editable = data.config.filter((entry) => entry.definition.editable !== false);
  const fixed = data.config.filter((entry) => entry.definition.editable === false);
  const flags = data.flags.filter((flag) => matches(flag.key, flagLabel(flag).name + " " + flag.description));

  // Every save answers with the full list, so a success replaces the page data.
  const apply = async (run: () => Promise<AdminResult>) => {
    const result = await run();
    if (result.status === "ok") {
      setData(result.data);
      setEditing(null);
    }
    return result;
  };

  const editingEntry = editing?.kind === "config" ? data.config.find((entry) => entry.key === editing.key) : undefined;
  const editingFlag = editing?.kind === "flag" ? data.flags.find((flag) => flag.key === editing.key) : undefined;

  return (
    <>
      <PageHeader
        title={title}
        subtitle={subtitle}
        actions={
          <label className="ad-btn" style={{ cursor: "text", paddingRight: 14 }}>
            <IconSearch size={16} />
            <input
              type="search"
              value={query}
              onChange={(event) => setQuery(event.target.value)}
              placeholder="Tìm khoá"
              aria-label="Tìm khoá"
              style={{
                border: "none",
                outline: "none",
                boxShadow: "none",
                background: "transparent",
                width: query ? `${Math.min(28, query.length + 2)}ch` : 66,
                fontSize: 14,
                fontWeight: 600,
                color: "var(--color-text-primary)",
                padding: 0,
              }}
            />
          </label>
        }
      />

      <div role="tablist" aria-label="Loại cấu hình" className="flex" style={{ gap: 24, borderBottom: "1px solid var(--color-border-default)" }}>
        <TabButton current={tab === "values"} onSelect={() => setTab("values")} label="Giá trị" count={editable.length} />
        <TabButton current={tab === "flags"} onSelect={() => setTab("flags")} label="Cờ tính năng" count={data.flags.length} />
        <TabButton current={tab === "limits"} onSelect={() => setTab("limits")} label="Giới hạn chỉ đọc" count={fixed.length} />
      </div>

      {tab === "values" ? (
        <div className="grid2 grid items-start" style={{ gridTemplateColumns: "minmax(0,1.6fr) minmax(0,1fr)", gap: 16 }}>
          <ConfigTable
            entries={editable.filter((entry) => matches(entry.key, configLabel(entry.key, entry.definition.description) + " " + entry.definition.description))}
            selectedKey={editing?.kind === "config" ? editing.key : null}
            onEdit={(key) => setEditing({ kind: "config", key })}
          />
          <FlagsCard flags={flags} onEdit={(key) => setEditing({ kind: "flag", key })} onSeeAll={() => setTab("flags")} />
        </div>
      ) : null}
      {tab === "flags" ? <FlagsCard flags={flags} onEdit={(key) => setEditing({ kind: "flag", key })} /> : null}
      {tab === "limits" ? (
        <ConfigTable entries={fixed.filter((entry) => matches(entry.key, entry.definition.description))} selectedKey={null} />
      ) : null}

      {editingEntry ? <ConfigDialog key={`${editingEntry.key}:${editingEntry.version}`} entry={editingEntry} apply={apply} onClose={() => setEditing(null)} /> : null}
      {editingFlag ? <FlagDialog key={`${editingFlag.key}:${editingFlag.version}`} flag={editingFlag} apply={apply} onClose={() => setEditing(null)} /> : null}
    </>
  );
}

function TabButton({ current, onSelect, label, count }: { current: boolean; onSelect: () => void; label: string; count: number }) {
  return (
    <button
      type="button"
      role="tab"
      aria-selected={current}
      onClick={onSelect}
      style={{
        padding: "0 2px 12px 2px",
        border: "none",
        borderBottom: current ? "2px solid var(--color-action-primary)" : "2px solid transparent",
        background: "transparent",
        fontSize: 15,
        fontWeight: current ? 600 : 400,
        color: current ? "var(--color-text-primary)" : "var(--color-text-secondary)",
        cursor: "pointer",
      }}
    >
      {label} <span style={{ color: "var(--color-text-disabled)", fontWeight: current ? 500 : 400 }}>{count}</span>
    </button>
  );
}

function ConfigTable({ entries, selectedKey, onEdit }: { entries: AdminConfigEntry[]; selectedKey: string | null; onEdit?: (key: string) => void }) {
  const groups = new Map<string, AdminConfigEntry[]>();
  for (const entry of entries) {
    const group = configGroup(entry.key);
    groups.set(group, [...(groups.get(group) ?? []), entry]);
  }
  const columns = onEdit ? 4 : 3;
  return (
    <section className="ad-card" style={{ padding: 8, overflowX: "auto" }}>
      <table className="ad-table">
        <thead>
          <tr>
            <th>Khoá</th>
            <th>Giá trị</th>
            <th>Sửa lần cuối</th>
            {onEdit ? <th aria-label="Thao tác" /> : null}
          </tr>
        </thead>
        <tbody>
          {entries.length === 0 ? (
            <tr>
              <td colSpan={columns} style={{ color: "var(--color-text-secondary)" }}>
                Không có khoá nào khớp.
              </td>
            </tr>
          ) : null}
          {[...groups.entries()].map(([group, rows]) => (
            <GroupRows key={group} label={GROUP_LABELS[group] ?? group} rows={rows} columns={columns} selectedKey={selectedKey} onEdit={onEdit} />
          ))}
        </tbody>
      </table>
    </section>
  );
}

function GroupRows({ label, rows, columns, selectedKey, onEdit }: {
  label: string;
  rows: AdminConfigEntry[];
  columns: number;
  selectedKey: string | null;
  onEdit?: (key: string) => void;
}) {
  return (
    <>
      <tr>
        <td
          colSpan={columns}
          style={{ background: "var(--color-bg-subtle)", fontSize: 13, fontWeight: 600, color: "var(--color-text-secondary)", padding: "10px 16px" }}
        >
          {label}
        </td>
      </tr>
      {rows.map((entry) => (
        <tr key={entry.key} className={entry.key === selectedKey ? "sel" : undefined}>
          {/* width 100% + max-width 0: this column takes the spare width and long names end in "…".
              The 220px floor keeps short names readable on phones; the card scrolls sideways instead. */}
          <td style={{ width: "100%", maxWidth: 0, minWidth: 220 }}>
            <div className="flex flex-col" style={{ gap: 2 }} title={plainDescription(entry.definition.description)}>
              <span className="truncate" style={{ fontWeight: 600 }}>
                {configLabel(entry.key, entry.definition.description)}
              </span>
              <span className="mono truncate" style={{ fontSize: 12, color: "var(--color-text-disabled)" }}>
                {entry.key}
              </span>
            </div>
          </td>
          <td className="num" style={{ whiteSpace: "nowrap" }}>
            <span className="inline-flex items-center" style={{ gap: 6 }}>
              <span style={{ fontWeight: 600 }}>{shortValue(entry.definition, entry.value)}</span>
              {!entry.isDefault ? <Chip tone="warning">Đã đổi</Chip> : null}
            </span>
          </td>
          <td className="num" style={{ color: "var(--color-text-disabled)", whiteSpace: "nowrap" }} title={lastChangeTitle(entry.lastChange)}>
            {entry.lastChange ? relativeDay(entry.lastChange.updatedAt) : "—"}
          </td>
          {onEdit ? (
            <td style={{ textAlign: "right" }}>
              <button type="button" className="ad-btn" style={{ height: 34, padding: "0 12px" }} onClick={() => onEdit(entry.key)}>
                <IconPencil />
                Sửa
              </button>
            </td>
          ) : null}
        </tr>
      ))}
    </>
  );
}

function lastChangeTitle(lastChange: LastChange): string | undefined {
  return lastChange ? `${formatDateTime(lastChange.updatedAt)} · ${lastChange.updatedBy}` : undefined;
}

function FlagsCard({ flags, onEdit, onSeeAll }: { flags: AdminFlag[]; onEdit: (key: string) => void; onSeeAll?: () => void }) {
  return (
    <section className="ad-card">
      <CardTitle
        aside={
          onSeeAll ? (
            <button
              type="button"
              onClick={onSeeAll}
              style={{ border: "none", background: "transparent", padding: 0, fontSize: 14, fontWeight: 600, color: "var(--color-text-link)", cursor: "pointer" }}
            >
              Xem tất cả
            </button>
          ) : undefined
        }
      >
        Cờ tính năng
      </CardTitle>
      {flags.length === 0 ? (
        <p style={{ margin: 0, fontSize: 14, color: "var(--color-text-secondary)" }}>Không có cờ nào khớp.</p>
      ) : null}
      {flags.map((flag) => {
        const label = flagLabel(flag);
        const audience = flagAudience(flag);
        return (
          <button
            key={flag.key}
            type="button"
            onClick={() => onEdit(flag.key)}
            aria-label={`${label.name}: ${audience}. Sửa`}
            className="flex w-full items-center text-left"
            style={{
              gap: 16,
              padding: "14px 0",
              border: "none",
              borderTop: "1px solid var(--color-border-divider)",
              background: "transparent",
              color: "var(--color-text-primary)",
              cursor: "pointer",
            }}
          >
            <SwitchVisual on={flag.enabled} />
            <span className="flex grow flex-col" style={{ gap: 2, minWidth: 0 }}>
              <span style={{ fontSize: 14, fontWeight: 600 }}>{label.name}</span>
              <span style={{ fontSize: 13, color: "var(--color-text-disabled)" }}>{label.caption}</span>
            </span>
            <Chip tone={flag.enabled ? "blue" : "neutral"}>{audience}</Chip>
          </button>
        );
      })}
    </section>
  );
}

function SwitchVisual({ on }: { on: boolean }) {
  return (
    <span
      aria-hidden="true"
      className="relative inline-block"
      style={{
        width: 44,
        height: 26,
        flexShrink: 0,
        borderRadius: 999,
        background: on ? "var(--color-action-primary)" : "var(--color-bg-switch-off)",
      }}
    >
      <span
        className="absolute"
        style={{
          top: 3,
          ...(on ? { right: 3 } : { left: 3 }),
          width: 20,
          height: 20,
          borderRadius: 999,
          background: "var(--color-bg-surface)",
          boxShadow: "0 1px 3px color-mix(in srgb, var(--color-text-primary) 20%, transparent)",
        }}
      />
    </span>
  );
}

// ---------- Popup (AdConfigEdit) ----------

function Dialog({ title, subtitle, onClose, children }: { title: string; subtitle: string; onClose: () => void; children: ReactNode }) {
  useEffect(() => {
    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape") onClose();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [onClose]);

  return (
    <div
      className="fixed inset-0 flex items-center justify-center"
      style={{ background: "color-mix(in srgb, var(--color-text-primary) 38%, transparent)", zIndex: 10, padding: 16 }}
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose();
      }}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="config-dialog-title"
        className="flex flex-col"
        style={{
          width: 520,
          maxWidth: "100%",
          maxHeight: "calc(100vh - 32px)",
          overflowY: "auto",
          background: "var(--color-bg-surface)",
          borderRadius: 24,
          padding: 28,
          gap: 20,
          boxShadow: "0 40px 100px color-mix(in srgb, var(--color-text-primary) 30%, transparent)",
        }}
      >
        <div className="flex items-start justify-between" style={{ gap: 16 }}>
          <div className="flex flex-col" style={{ gap: 4, minWidth: 0 }}>
            <h2 id="config-dialog-title" style={{ margin: 0, fontSize: 20, fontWeight: 600 }}>
              {title}
            </h2>
            <span className="mono" style={{ fontSize: 12, color: "var(--color-text-disabled)" }}>
              {subtitle}
            </span>
          </div>
          <button
            type="button"
            aria-label="Đóng"
            onClick={onClose}
            className="flex items-center justify-center"
            style={{ width: 36, height: 36, flexShrink: 0, borderRadius: 10, border: "none", background: "var(--color-bg-subtle)", color: "var(--color-text-primary)", cursor: "pointer" }}
          >
            <IconX />
          </button>
        </div>
        {children}
      </div>
    </div>
  );
}

const DIALOG_TEXT: CSSProperties = { margin: 0, fontSize: 14, lineHeight: "21px", color: "var(--color-text-secondary)" };

function Comparison({ before, after }: { before: string; after: string }) {
  return (
    <div className="grid" style={{ gridTemplateColumns: "1fr 1fr", gap: 12 }}>
      <div className="flex flex-col" style={{ borderRadius: 14, background: "var(--color-bg-subtle)", padding: 14, gap: 4, minWidth: 0 }}>
        <span style={{ fontSize: 12, color: "var(--color-text-disabled)" }}>Hiện tại</span>
        <span className="num break-words" style={{ fontSize: 16, fontWeight: 600, whiteSpace: "pre-line" }}>
          {before}
        </span>
      </div>
      <div className="flex flex-col" style={{ borderRadius: 14, background: "var(--color-tint-blue)", padding: 14, gap: 4, minWidth: 0 }}>
        <span style={{ fontSize: 12, color: "var(--color-action-primary-pressed)" }}>Sau khi lưu</span>
        <span className="num break-words" style={{ fontSize: 16, fontWeight: 600, color: "var(--color-action-primary-pressed)", whiteSpace: "pre-line" }}>
          {after}
        </span>
      </div>
    </div>
  );
}

function ErrorLine({ message }: { message: string | null }) {
  if (!message) return null;
  return (
    <p role="alert" style={{ margin: 0, fontSize: 13, color: "var(--color-status-danger)" }}>
      {message}
    </p>
  );
}

function Footer({ left, pending, onCancel, onSave }: { left?: ReactNode; pending: boolean; onCancel: () => void; onSave: () => void }) {
  return (
    <>
      <div className="flex items-center justify-between" style={{ gap: 12 }}>
        <span>{left}</span>
        <span className="flex" style={{ gap: 10 }}>
          <button type="button" className="ad-btn" onClick={onCancel} disabled={pending}>
            Huỷ
          </button>
          <button type="button" className="ad-btn pri" onClick={onSave} disabled={pending} style={{ opacity: pending ? 0.7 : 1 }}>
            {pending ? "Đang lưu…" : "Lưu thay đổi"}
          </button>
        </span>
      </div>
      <span style={{ fontSize: 12, color: "var(--color-text-disabled)" }}>
        Thay đổi có hiệu lực trong vòng 1 giờ, khi app tải lại cấu hình. Được ghi vào nhật ký.
      </span>
    </>
  );
}

function OptionChip({ selected, onSelect, children }: { selected: boolean; onSelect: () => void; children: ReactNode }) {
  return (
    <button
      type="button"
      role="radio"
      aria-checked={selected}
      onClick={onSelect}
      className="flex items-center justify-center"
      style={{
        height: 36,
        minWidth: 52,
        padding: "0 12px",
        borderRadius: 999,
        fontSize: 14,
        fontWeight: 600,
        cursor: "pointer",
        ...(selected
          ? { background: "var(--color-action-ink)", color: "var(--color-text-on-ink)", border: "1px solid var(--color-action-ink)" }
          : { background: "var(--color-bg-surface)", color: "var(--color-text-primary)", border: "1px solid var(--color-border-default)" }),
      }}
    >
      {children}
    </button>
  );
}

function ConfigDialog({ entry, apply, onClose }: { entry: AdminConfigEntry; apply: (run: () => Promise<AdminResult>) => Promise<AdminResult>; onClose: () => void }) {
  const { definition } = entry;
  const [text, setText] = useState(toInputText(definition, entry.value));
  const [reset, setReset] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const parsed = reset ? ({ ok: true, value: definition.default } as const) : parseConfigInput(definition, text);
  const after = parsed.ok ? describeValue(definition, parsed.value) : "—";
  const edit = (value: string) => {
    setText(value);
    setReset(false);
    setError(null);
  };

  const save = () => {
    if (!parsed.ok) return setError(parsed.message);
    if (!reset && sameValue(parsed.value, entry.value)) return setError("Chưa có gì thay đổi.");
    const value: ConfigValue = parsed.value;
    startTransition(async () => {
      const result = await apply(() =>
        reset ? resetConfigValue(entry.key, entry.version) : saveConfigValue(entry.key, value, entry.version),
      );
      if (result.status === "error") setError(result.reason ? `${result.message} (${result.reason})` : result.message);
    });
  };

  const limits = describeLimits(definition);
  const inputId = `config-${entry.key}`;

  return (
    <Dialog title={configLabel(entry.key, definition.description)} subtitle={entry.key} onClose={onClose}>
      <p style={DIALOG_TEXT}>
        {plainDescription(definition.description)} {limits ? `${limits}. ` : ""}Mặc định: {describeValue(definition, definition.default)}.
      </p>
      {definition.type === "enum" ? (
        <div role="radiogroup" aria-label="Giá trị" className="flex flex-wrap" style={{ gap: 8 }}>
          {definition.values?.map((value) => (
            <OptionChip key={value} selected={text === value} onSelect={() => edit(value)}>
              {value}
            </OptionChip>
          ))}
        </div>
      ) : definition.type === "pair_list" ? (
        <textarea
          id={inputId}
          aria-label="Giá trị"
          className="ad-field mono"
          rows={8}
          value={text}
          onChange={(event) => edit(event.target.value)}
          aria-invalid={error !== null}
          autoFocus
        />
      ) : (
        <input
          id={inputId}
          aria-label="Giá trị"
          className="ad-field"
          type={definition.type === "time" ? "time" : "text"}
          inputMode={definition.type === "integer" ? "numeric" : undefined}
          value={text}
          onChange={(event) => edit(event.target.value)}
          aria-invalid={error !== null}
          autoFocus
          style={{ width: "100%" }}
        />
      )}
      <ErrorLine message={error ?? (!parsed.ok && text.trim() !== "" ? parsed.message : null)} />
      <Comparison before={describeValue(definition, entry.value)} after={after} />
      <Footer
        pending={pending}
        onCancel={onClose}
        onSave={save}
        left={
          !entry.isDefault ? (
            <button
              type="button"
              onClick={() => {
                setText(toInputText(definition, definition.default));
                setReset(true);
                setError(null);
              }}
              style={{ border: "none", background: "transparent", padding: 0, fontSize: 14, fontWeight: 600, color: "var(--color-text-link)", cursor: "pointer" }}
            >
              Về mặc định
            </button>
          ) : undefined
        }
      />
    </Dialog>
  );
}

function FlagDialog({ flag, apply, onClose }: { flag: AdminFlag; apply: (run: () => Promise<AdminResult>) => Promise<AdminResult>; onClose: () => void }) {
  const [enabled, setEnabled] = useState(flag.enabled);
  const [percentage, setPercentage] = useState(String(flag.percentage));
  const [userIds, setUserIds] = useState(flag.userIds.join("\n"));
  const [error, setError] = useState<{ field?: string; message: string } | null>(null);
  const [pending, startTransition] = useTransition();

  const current: FlagInput = { enabled: flag.enabled, percentage: flag.percentage, userIds: flag.userIds };
  const parsed = parseFlagInput(enabled, percentage, userIds);
  const describe = (state: FlagInput) => flagAudience(state);

  const save = () => {
    if (!parsed.ok) return setError({ field: parsed.field, message: parsed.message });
    const sorted = (state: FlagInput) => ({ ...state, userIds: [...state.userIds].sort() });
    if (sameValue(sorted(parsed.value), sorted(current))) return setError({ message: "Chưa có gì thay đổi." });
    const value = parsed.value;
    startTransition(async () => {
      const result = await apply(() => saveFlag(flag.key, value, flag.version));
      if (result.status === "error") setError({ message: result.reason ? `${result.message} (${result.reason})` : result.message });
    });
  };

  const label = flagLabel(flag);
  return (
    <Dialog title={label.name} subtitle={flag.key} onClose={onClose}>
      <p style={DIALOG_TEXT}>{plainDescription(flag.description)}</p>
      <button
        type="button"
        role="switch"
        aria-checked={enabled}
        onClick={() => {
          setEnabled(!enabled);
          setError(null);
        }}
        className="flex items-center"
        style={{ gap: 12, border: "none", background: "transparent", padding: 0, fontSize: 14, fontWeight: 600, color: "var(--color-text-primary)", cursor: "pointer" }}
      >
        <SwitchVisual on={enabled} />
        {enabled ? "Đang bật" : "Đang tắt"}
      </button>
      <label className="flex flex-col" style={{ gap: 8 }}>
        <span style={{ fontSize: 14, fontWeight: 600 }}>Phần trăm người dùng</span>
        <input
          className="ad-field"
          inputMode="numeric"
          value={percentage}
          onChange={(event) => {
            setPercentage(event.target.value);
            setError(null);
          }}
          aria-invalid={error?.field === "percentage"}
          style={{ width: 160 }}
        />
      </label>
      <label className="flex flex-col" style={{ gap: 8 }}>
        <span style={{ fontSize: 14, fontWeight: 600 }}>Người dùng luôn bật</span>
        <textarea
          className="ad-field mono"
          rows={3}
          placeholder="Mỗi dòng một mã người dùng"
          value={userIds}
          onChange={(event) => {
            setUserIds(event.target.value);
            setError(null);
          }}
          aria-invalid={error?.field === "userIds"}
          style={{ fontSize: 12 }}
        />
      </label>
      <p style={{ ...DIALOG_TEXT, fontSize: 13, lineHeight: "19px" }}>
        Tắt thì tắt với mọi người. Bật thì người trong danh sách luôn có, những người khác theo phần trăm.
      </p>
      <ErrorLine message={error?.message ?? null} />
      <Comparison before={describe(current)} after={parsed.ok ? describe(parsed.value) : "—"} />
      <Footer pending={pending} onCancel={onClose} onSave={save} />
    </Dialog>
  );
}
