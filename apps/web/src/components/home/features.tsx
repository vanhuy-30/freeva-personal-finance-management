import type { CSSProperties, ReactNode } from "react";

function Keypad() {
  return (
    <div className="mock" style={{ width: "100%", maxWidth: 260 }}>
      <span className="num mock-amount">29.000 ₫</span>
      <div className="keys">
        {["1", "2", "3", "000", "0"].map((k) => (
          <span key={k} className="num key">
            {k}
          </span>
        ))}
        <span className="key save">Lưu</span>
      </div>
    </div>
  );
}

function Bars({ rows }: { rows: [name: string, amount: string, pct: number, tone: string][] }) {
  return (
    <div className="mock-rows">
      {rows.map(([name, amount, pct, tone]) => (
        <div key={name} className="mock-row">
          <div className="tile-row">
            <span className="mock-name">{name}</span>
            <span className="num mock-muted">{amount}</span>
          </div>
          <div className="mock-track" aria-hidden="true">
            <div className={`grow ${tone}`} style={{ width: `${pct}%` }} />
          </div>
        </div>
      ))}
    </div>
  );
}

function Donut() {
  // Chart order: blue → violet → cyan → lavender ("Khác").
  const segs: [name: string, tone: string, len: number, offset: number][] = [
    ["Ăn uống", "blue", 90, 0],
    ["Nhà cửa", "violet", 60, -92],
    ["Đi lại", "cyan", 44, -154],
    ["Khác", "lavender", 24, -200],
  ];
  return (
    <div className="donut">
      <svg aria-hidden="true" width="96" height="96" viewBox="0 0 96 96">
        {segs.map(([name, tone, len, offset]) => (
          <circle key={name} className={`seg ${tone}`} cx="48" cy="48" r="36" fill="none" strokeWidth="14" strokeDasharray={`${len} ${226 - len}`} strokeDashoffset={offset} transform="rotate(-90 48 48)" />
        ))}
      </svg>
      <div className="donut-legend">
        {segs.map(([name, tone]) => (
          <span key={name}>
            <span className={`swatch ${tone}`} />
            {name}
          </span>
        ))}
      </div>
    </div>
  );
}

function Goal() {
  return (
    <div className="mock" style={{ width: "100%", gap: 8 }}>
      <div className="tile-row">
        <span className="mock-name">Quỹ dự phòng</span>
        <span className="num mock-muted">45%</span>
      </div>
      <div className="mock-track" aria-hidden="true">
        <div className="grow goal" style={{ width: "45%" }} />
      </div>
      <span className="mock-note">Giữ nhịp này thì tháng 8 năm sau đủ</span>
    </div>
  );
}

function Wallets() {
  return (
    <div className="mock-rows tight">
      {[
        ["Tiền mặt", "1.850.000"],
        ["Ngân hàng", "18.240.000"],
      ].map(([name, amount]) => (
        <div key={name} className="wallet">
          <span>{name}</span>
          <span className="num">{amount}</span>
        </div>
      ))}
    </div>
  );
}

const FEATURES: { title: string; text: string; tone: string; art: ReactNode }[] = [
  { title: "Ghi chi tiêu", text: "Gõ số, chọn danh mục là xong. Danh mục hay dùng luôn nằm ở đầu.", tone: "wide tint-blue", art: <Keypad /> },
  {
    title: "Ngân sách",
    text: "Đặt mức chi cho từng khoản. Sắp chạm mức thì app nhắc.",
    tone: "plain",
    art: (
      <Bars
        rows={[
          ["Ăn uống", "3,2 / 4 tr", 80, "violet"],
          ["Đi lại", "680k / 1,5 tr", 45, "blue"],
        ]}
      />
    ),
  },
  { title: "Báo cáo", text: "Xem tiền đi đâu theo tuần, tháng hoặc năm.", tone: "plain", art: <Donut /> },
  { title: "Mục tiêu", text: "Để dành cho từng việc và biết bao giờ thì đủ.", tone: "tint-sky", art: <Goal /> },
  { title: "Nhiều ví", text: "Tiền mặt, ngân hàng, ví điện tử, thẻ tín dụng. Xem chung một chỗ.", tone: "tint-violet", art: <Wallets /> },
];

/** "Freeva có gì": five numbered cards, each with a small piece of the app. */
export function Features() {
  return (
    <section id="features" className="features anchor">
      <div className="wrap features-in">
        <div className="sec-head" data-reveal>
          <h2>Freeva có gì</h2>
          <p className="lead">Những phần bạn sẽ mở mỗi ngày.</p>
        </div>
        <div className="feat-grid">
          {FEATURES.map((f, i) => (
            <article key={f.title} className={`feat ${f.tone}`} data-reveal style={{ "--reveal-delay": `${(i % 3) * 90}ms` } as CSSProperties}>
              <span className="num feat-n">{String(i + 1).padStart(2, "0")}</span>
              <div className="feat-copy">
                <h3>{f.title}</h3>
                <p>{f.text}</p>
              </div>
              <div className="feat-art">{f.art}</div>
            </article>
          ))}
        </div>
      </div>
    </section>
  );
}
