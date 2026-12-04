/**
 * WA-P7-E01: staff edit the FAQ on web admin (Nội dung); pages read it from `GET /api/v1/faq`.
 * The lists below are what the database was seeded with and stay as the fallback when the API
 * cannot be reached (also at build time).
 */

/** Short FAQ on the home page (board W1 · 1). "Freeva có mất phí không?" returns once pricing is decided. */
export const HOME_FAQ: [string, string][] = [
  ["Có cần liên kết tài khoản ngân hàng không?", "Không. Bạn tự ghi các khoản thu chi, Freeva không đọc dữ liệu ngân hàng của bạn."],
  ["Đổi điện thoại có mất dữ liệu không?", "Không. Dữ liệu nằm trong tài khoản Freeva, đăng nhập máy mới là có lại đủ."],
  ["Đang dùng app khác, chuyển qua được không?", "Được. Xuất tệp CSV từ app cũ rồi nhập vào Freeva, xem trước được và hoàn tác cả lô nếu chưa ưng."],
];

/** Full FAQ on the support page (board W1 · 4). */
export const SUPPORT_FAQ: [string, string][] = [
  ["Ghi một khoản chi thế nào?", "Chạm nút + ở giữa thanh dưới, nhập số tiền, chọn danh mục rồi lưu. Ví và ngày lấy sẵn lần gần nhất."],
  ["Chuyển tiền giữa hai ví?", "Chạm nút +, chọn Chuyển, chọn ví đi và ví nhận rồi nhập số tiền. Số dư hai ví cập nhật cùng lúc."],
  ["Xoá nhầm giao dịch thì sao?", "Chạm Hoàn tác ngay khi vừa xoá. Sau đó vẫn khôi phục được trong Giao dịch, mục Đã xoá."],
  ["Tháng tài chính là gì?", "Là khoảng tính thu chi mỗi tháng. Nếu lương về ngày 5, chọn Tháng tính từ ngày 5 trong Cá nhân để số liệu khớp với bạn."],
  ["Khoá app bằng PIN, Face ID", "Vào Cá nhân, Bảo mật để đặt mã PIN. Có PIN rồi thì bật được Face ID. Không đặt PIN thì app không khoá."],
  ["Dữ liệu của tôi có an toàn?", "Dữ liệu lưu trong tài khoản Freeva của bạn nên đổi máy không mất. Bạn có thể khoá app bằng PIN để người khác không xem được."],
  ["Quên mật khẩu?", "Ở màn Đăng nhập, chạm Quên mật khẩu và nhập email. Mở link trong email trên điện thoại đã cài Freeva để đặt mật khẩu mới."],
  ["Nhập dữ liệu từ app khác?", "Vào Cá nhân, Nhập từ app khác, chọn tệp CSV. Freeva cho xem trước và hoàn tác được cả lô."],
];

export type FaqPlacement = "web_support" | "web_home";
export type FaqPair = [string, string];

/** Items from `GET /api/v1/faq`, or null when the body is not what the API sends. */
export function parseFaq(body: unknown): FaqPair[] | null {
  const items = (body as { items?: unknown } | null)?.items;
  if (!Array.isArray(items)) return null;
  const pairs: FaqPair[] = [];
  for (const item of items) {
    const { question, answer } = (item ?? {}) as { question?: unknown; answer?: unknown };
    if (typeof question !== "string" || typeof answer !== "string") return null;
    pairs.push([question, answer]);
  }
  return pairs;
}
