import Link from "next/link";
import { routes } from "@/lib/site";
import { Icon, type IconName } from "../icon";

const POINTS: [IconName, string, string][] = [
  ["shield", "Không quảng cáo, không bán dữ liệu", "Số liệu của bạn chỉ dùng để app chạy cho chính bạn."],
  ["lock", "Khoá bằng PIN hoặc Face ID", "Chưa mở khoá thì không hiện số tiền nào, kể cả lúc chuyển app."],
  ["download", "Muốn đi lúc nào cũng được", "Xuất toàn bộ dữ liệu về máy, hoặc xoá hẳn tài khoản ngay trong app."],
];

/** Privacy block on ink: what Freeva keeps and what it does not. Claims are W1-approved and true today. */
export function Privacy() {
  return (
    <section id="privacy" className="privacy anchor">
      <div className="wrap">
        <div className="privacy-box" data-reveal>
          <div className="privacy-left">
            <h2>Freeva giữ gì, không giữ gì</h2>
            <p className="privacy-sub">Freeva chỉ giữ những gì cần để app chạy cho bạn.</p>
            <div className="lock-tile" aria-hidden="true">
              <span className="lock-icon">
                <Icon name="lock" size={22} />
              </span>
              <span className="lock-text">
                <span className="lock-label">Nhập mã PIN</span>
                <span className="lock-dots">
                  {[0, 1, 2, 3, 4, 5].map((n) => (
                    <span key={n} className={n < 4 ? "on" : undefined} />
                  ))}
                </span>
              </span>
              <span className="lock-balance">
                <span className="lock-label">Tổng số dư</span>
                <span className="num lock-hidden">•••••••• ₫</span>
              </span>
            </div>
            <Link className="privacy-link" href={routes.privacyPolicy}>
              Đọc Chính sách bảo mật
            </Link>
          </div>
          <div className="privacy-points">
            {POINTS.map(([icon, title, text]) => (
              <div key={title} className="point">
                <span className="point-icon">
                  <Icon name={icon} size={22} />
                </span>
                <span className="point-copy">
                  <span className="point-title">{title}</span>
                  <span className="point-text">{text}</span>
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
