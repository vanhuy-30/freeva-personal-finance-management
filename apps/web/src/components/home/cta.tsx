import { PhoneHome, PhoneReports } from "../app-mock";
import { StoreButtons } from "../store-buttons";

export function Cta() {
  return (
    <section id="download" className="cta-sec">
      <div className="cta-card">
        <div className="grid-bg" aria-hidden="true" style={{ position: "absolute", inset: 0 }} />
        <div className="wrap cta-copy">
          <div className="cta-inner">
            <h2 className="cta-h2">Bắt đầu từ ly cà phê sáng nay</h2>
            <p className="cta-p">
              Tạo tài khoản bằng email, chưa tới một phút.<span className="hide-sm"> Ghi khoản đầu tiên, phần cộng trừ để Freeva lo.</span>
            </p>
            <div className="hide-sm">
              <StoreButtons onBlue />
            </div>
            <div className="only-sm" style={{ width: "100%" }}>
              <StoreButtons full onBlue />
            </div>
          </div>
        </div>
        <div className="hide-md" style={{ position: "absolute", right: 220, top: 90, transform: "rotate(-8deg)", zIndex: 1 }}>
          <PhoneReports w={270} h={560} />
        </div>
        <div className="hide-md" style={{ position: "absolute", right: 40, top: 60, transform: "rotate(6deg)", zIndex: 2 }}>
          <PhoneHome w={300} h={620} className="" />
        </div>
        <div className="only-md" style={{ position: "relative", justifyContent: "center", marginTop: 24, height: 300, overflow: "hidden" }}>
          <PhoneHome w={280} h={580} className="" />
        </div>
      </div>
    </section>
  );
}
