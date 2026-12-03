import { IconMessage } from "../../icons";
import { ComingSoon } from "../../ui";

export const metadata = { title: "Góp ý · Freeva Admin" };

// WA-P2-105 · board AdFeedback.dc.html. No admin API to read feedback yet.
export default function FeedbackPage() {
  return (
    <ComingSoon
      title="Góp ý"
      subtitle="Người dùng gửi từ màn Góp ý trong app."
      icon={<IconMessage size={20} />}
      gap="Chưa có API admin để xem góp ý (hiện chỉ có POST /feedback từ app). Cần thêm danh sách, chi tiết và trạng thái đã xử lý."
    />
  );
}
