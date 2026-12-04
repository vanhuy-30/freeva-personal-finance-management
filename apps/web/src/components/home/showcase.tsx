import { PhoneReports } from "../app-mock";

const POINTS: { title: string; text: string; mobile: string }[] = [
  { title: "Tiền đi đâu", text: "Mỗi khoản xếp đúng danh mục, khoản nào lớn nhất hiện ngay đầu.", mobile: "Mỗi khoản xếp đúng danh mục, khoản lớn nhất hiện ngay đầu." },
  { title: "So với tháng trước", text: "Tiêu nhiều hơn hay ít hơn, chênh bao nhiêu, nói thẳng bằng con số.", mobile: "Tiêu nhiều hơn hay ít hơn, chênh bao nhiêu, nói thẳng bằng con số." },
  { title: "Để dành được bao nhiêu", text: "Tỷ lệ tiết kiệm của tháng, để biết mình đang đi đúng hướng.", mobile: "Tỷ lệ tiết kiệm của tháng, để biết mình đang đi đúng hướng." },
  { title: "Xem theo tuần, tháng, năm", text: "Chạm một lần để đổi khung thời gian, số liệu cập nhật theo.", mobile: "Chạm một lần để đổi khung thời gian." },
];

function Callout({ title, text, align }: { title: string; text: string; align: "left" | "right" }) {
  return (
    <div style={{ position: "relative", display: "flex", flexDirection: "column", gap: 6, textAlign: align, padding: "22px 0" }}>
      <h3 style={{ margin: 0, fontSize: 22, lineHeight: "28px", fontWeight: 600, letterSpacing: -0.4 }}>{title}</h3>
      <p style={{ margin: 0, fontSize: 16, lineHeight: "25px", color: "var(--web-muted)" }}>{text}</p>
      <span
        aria-hidden="true"
        style={{ position: "absolute", top: 34, [align]: -28, width: 12, height: 12, [align === "right" ? "marginRight" : "marginLeft"]: -6, borderRadius: 999, background: "var(--color-action-primary)", boxShadow: "0 0 0 6px var(--color-tint-blue)" }}
      />
    </div>
  );
}

export function Showcase() {
  const halo = "radial-gradient(closest-side, var(--color-tint-blue), transparent)";
  return (
    <section style={{ background: "var(--web-white)" }}>
      <div className="wrap show-wrap">
        <div className="show-head">
          <h2 className="sec-h2" style={{ maxWidth: 920 }}>Nhìn một lần là hiểu tháng này</h2>
          <p className="sec-p" style={{ maxWidth: 540 }}>Không bảng tính, không công thức. Báo cáo tự xếp gọn để bạn đọc trong lúc chờ thang máy.</p>
        </div>
        <div className="show">
          <div className="hide-md" style={{ flexDirection: "column", display: "flex" }}>
            <Callout {...POINTS[0]} align="right" />
            <Callout {...POINTS[1]} align="right" />
          </div>
          <div style={{ position: "relative", display: "flex", justifyContent: "center" }}>
            <div aria-hidden="true" className="show-halo" style={{ position: "absolute", borderRadius: 999, background: halo }} />
            <div style={{ position: "relative" }} className="hide-md">
              <PhoneReports w={320} h={660} />
            </div>
            <div style={{ position: "relative" }} className="only-md">
              <PhoneReports w={290} h={600} />
            </div>
          </div>
          <div className="hide-md" style={{ flexDirection: "column", display: "flex" }}>
            <Callout {...POINTS[2]} align="left" />
            <Callout {...POINTS[3]} align="left" />
          </div>
          <div className="only-md" style={{ flexDirection: "column" }}>
            {POINTS.map((p) => (
              <div key={p.title} style={{ display: "flex", gap: 14, padding: "16px 0", borderTop: "1px solid var(--web-line)" }}>
                <span aria-hidden="true" style={{ width: 10, height: 10, margin: "8px 3px 0 3px", flexShrink: 0, borderRadius: 999, background: "var(--color-action-primary)", boxShadow: "0 0 0 5px var(--color-tint-blue)" }} />
                <span style={{ display: "flex", flexDirection: "column", gap: 4 }}>
                  <span style={{ fontSize: 18, lineHeight: "24px", fontWeight: 600, letterSpacing: -0.3 }}>{p.title}</span>
                  <span style={{ fontSize: 15, lineHeight: "23px", color: "var(--web-muted)" }}>{p.mobile}</span>
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
