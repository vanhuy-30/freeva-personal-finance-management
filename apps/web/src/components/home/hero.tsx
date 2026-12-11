import { CountUp } from "../motion/count-up";
import { routes } from "@/lib/site";

const WEEK = [
  ["T2", 42],
  ["T3", 68],
  ["T4", 51],
  ["T5", 88],
  ["T6", 60],
  ["T7", 96],
  ["CN", 34],
] as const;

/** Home hero: copy on the left, a mosaic of app pieces on the right (spec: website-v2-design.md, "Hero"). */
export function Hero() {
  return (
    <section className="hero">
      <div aria-hidden="true" className="hero-dots" />
      <div className="wrap hero-in">
        <div className="hero-copy">
          <span className="hero-kicker enter">Sắp ra mắt trên iPhone và Android</span>
          <h1 className="hero-h1 enter" style={{ animationDelay: "80ms" }}>
            Biết mình đã tiêu gì, <span className="hero-mark">còn bao nhiêu.</span>
          </h1>
          <p className="hero-p enter" style={{ animationDelay: "160ms" }}>
            Ghi một khoản chi mất vài giây. Không cần liên kết ngân hàng.
          </p>
          <div className="hero-ctas enter" style={{ animationDelay: "240ms" }}>
            <a className="btn" href={routes.download}>
              Tải app
            </a>
            <a className="btn-line" href={routes.features}>
              Xem tính năng
            </a>
          </div>
        </div>

        <div className="mosaic">
          <div className="tile t1">
            <span className="tile-label">Tháng này còn tiêu được</span>
            <span className="tile-big">
              <CountUp to={4131000} /> ₫
            </span>
            <div className="tile-track" aria-hidden="true">
              <div className="grow" style={{ width: "59%" }} />
            </div>
            <span className="num tile-note">Đã tiêu 5.869.000 / 10.000.000 ₫</span>
          </div>

          <div className="tile t2">
            <svg aria-hidden="true" width="64" height="64" viewBox="0 0 52 52">
              <circle className="ring-bg" cx="26" cy="26" r="21" fill="none" strokeWidth="6" />
              <circle className="ring" cx="26" cy="26" r="21" fill="none" strokeWidth="6" strokeLinecap="round" strokeDasharray="82 132" transform="rotate(-90 26 26)" />
            </svg>
            <span className="tile-stack">
              <span className="tile-title">Đi Đà Lạt</span>
              <span className="num tile-small">6,2 / 10 triệu</span>
            </span>
          </div>

          <div className="tile t3">
            <div className="tile-row">
              <span className="tile-title">Ăn uống</span>
              <span className="num tile-pct">80%</span>
            </div>
            <div className="tile-track violet" aria-hidden="true">
              <div className="grow" style={{ width: "80%" }} />
            </div>
            <span className="num tile-small muted">Còn 800.000 ₫</span>
          </div>

          <div className="tile t4">
            <div className="tile-row">
              <span className="tile-label">Chi tiêu tuần này</span>
              <span className="num tile-title">
                <CountUp to={2380000} /> ₫
              </span>
            </div>
            <div className="week" aria-hidden="true">
              {WEEK.map(([day, h], i) => (
                <span key={day} className="week-col">
                  <span className={`bar${i === 5 ? " on" : ""}`} style={{ height: `${h}%`, animationDelay: `${300 + i * 70}ms` }} />
                  <span className="week-d">{day}</span>
                </span>
              ))}
            </div>
          </div>

          <div className="tile t5">
            <span className="tile-check" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                <path d="M5 12l5 5L20 7" />
              </svg>
            </span>
            <span className="tile-stack" style={{ flex: 1 }}>
              <span className="tile-title">Đã lưu Cà phê</span>
              <span className="num tile-small">−29.000 ₫ · Tiền mặt · 8:05</span>
            </span>
            <span className="tile-undo">Hoàn tác</span>
          </div>
        </div>
      </div>
    </section>
  );
}
