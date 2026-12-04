import { Icon, type IconName } from "../icon";

const ITEMS: [IconName, string, string][] = [
  ["coffee", "Cà phê sữa đá", "−29.000"],
  ["up", "Lương tháng 11", "+18.500.000"],
  ["car", "Grab về nhà", "−42.000"],
  ["fork", "Bún chả", "−55.000"],
  ["wallet", "Tiền nhà", "−4.500.000"],
  ["bell", "Ăn uống 80%", "nhắc khéo"],
  ["up", "Thưởng dự án", "+5.000.000"],
  ["coffee", "Trà sữa với team", "−45.000"],
  ["car", "Đổ xăng", "−80.000"],
  ["fork", "Đi chợ cuối tuần", "−312.000"],
];

function Pill({ icon, name, amount }: { icon: IconName; name: string; amount: string }) {
  const color = amount.startsWith("+") ? "var(--color-money-income)" : amount.startsWith("−") ? "var(--web-muted)" : "var(--color-action-primary)";
  return (
    <span
      style={{
        display: "flex",
        alignItems: "center",
        gap: 10,
        height: 56,
        padding: "0 20px 0 8px",
        borderRadius: 999,
        background: "var(--web-white)",
        border: "1px solid var(--web-line)",
        whiteSpace: "nowrap",
        boxShadow: "0 6px 18px color-mix(in srgb, var(--color-action-primary-pressed) 6%, transparent)",
      }}
    >
      <span style={{ width: 40, height: 40, borderRadius: 999, background: "var(--color-tint-blue)", color: "var(--color-action-primary)", display: "flex", alignItems: "center", justifyContent: "center" }}>
        <Icon name={icon} size={18} />
      </span>
      <span style={{ fontSize: 15, fontWeight: 600 }}>{name}</span>
      <span className="num" style={{ fontSize: 15, fontWeight: 600, color }}>
        {amount}
      </span>
    </span>
  );
}

export function Marquee() {
  const row = (items: typeof ITEMS, key: string) => [...items, ...items].map(([i, n, a], k) => <Pill key={`${key}${k}`} icon={i} name={n} amount={a} />);
  const mask = "linear-gradient(90deg, transparent, black 10%, black 90%, transparent)";
  return (
    <section
      aria-label="Ví dụ các khoản thu chi"
      style={{ padding: "56px 0 8px 0", overflow: "hidden", display: "flex", flexDirection: "column", gap: 14, WebkitMaskImage: mask, maskImage: mask }}
    >
      <div className="marquee" aria-hidden="true">{row(ITEMS, "a")}</div>
      <div className="marquee marquee-r" aria-hidden="true">{row([...ITEMS].reverse(), "b")}</div>
    </section>
  );
}
