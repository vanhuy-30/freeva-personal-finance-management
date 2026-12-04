import { Glass, GlassBudget, GlassGoal, GlassIncome, PhoneHome, PhoneReports } from "../app-mock";
import { StoreButtons } from "../store-buttons";

export function Hero() {
  return (
    <section className="hero-sec">
      <div className="hero-card">
        <div className="grid-bg" aria-hidden="true" style={{ position: "absolute", inset: 0 }} />
        <div className="wrap hero-copy">
          <span className="glass-d hero-pill">
            <span className="hero-badge">Sắp ra mắt</span>
            <span className="hide-sm">Trên iPhone và Android</span>
            <span className="only-sm">iPhone và Android</span>
          </span>
          <h1 className="hero-h1">
            Tiêu thoải mái,
            <br />
            cuối tháng vẫn dư
          </h1>
          <p className="hero-p">
            Ghi chi tiêu trong vài giây và luôn biết mình còn bao nhiêu để tiêu. Không cần liên kết ngân hàng
            <span className="hide-sm">, nhẹ đầu hơn hẳn</span>.
          </p>
          <div className="hero-store hide-sm">
            <StoreButtons center onBlue />
          </div>
          <div className="hero-store only-sm" style={{ width: "100%" }}>
            <StoreButtons full onBlue />
          </div>
        </div>
        <div aria-hidden="true" className="hero-glow hide-md" />
        <div className="hide-md" style={{ position: "relative", zIndex: 2, width: 900, height: 560, margin: "72px auto 0 auto" }}>
          <div style={{ position: "absolute", left: "50%", top: 70, transform: "translateX(-118%) rotate(-9deg)", zIndex: 1, opacity: 0.96 }}>
            <PhoneReports w={280} h={580} />
          </div>
          <div style={{ position: "absolute", left: "50%", top: 0, transform: "translateX(-38%)", zIndex: 2 }}>
            <PhoneHome w={310} h={640} />
          </div>
          <Glass className="f1" style={{ left: -90, top: 0 }} width={270}>
            <GlassBudget />
          </Glass>
          <Glass className="f2" style={{ right: -20, top: 40 }} width={230}>
            <GlassIncome />
          </Glass>
          <Glass className="f3" style={{ right: 10, top: 330 }} width={240}>
            <GlassGoal />
          </Glass>
        </div>
        <div className="only-md" style={{ position: "relative", zIndex: 2, width: "100%", maxWidth: 390, height: 470, margin: "20px auto 0 auto" }}>
          <div style={{ position: "absolute", left: "50%", top: 0, transform: "translateX(-50%) scale(.84)", transformOrigin: "top center" }}>
            <PhoneHome />
          </div>
          <Glass className="f1" style={{ left: 6, top: 30 }} width={200}>
            <GlassBudget short />
          </Glass>
          <Glass className="f2" style={{ right: 6, top: 330 }} width={190}>
            <GlassGoal />
          </Glass>
        </div>
      </div>
    </section>
  );
}
