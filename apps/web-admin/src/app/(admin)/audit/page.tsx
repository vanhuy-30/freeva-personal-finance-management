import { IconHistory } from "../../icons";
import { ComingSoon } from "../../ui";

export const metadata = { title: "Nhật ký · Freeva Admin" };

// WA-P2-105 · board AdAudit.dc.html. No admin API to read the audit log yet.
export default function AuditPage() {
  return (
    <ComingSoon
      title="Nhật ký"
      subtitle="Mọi thao tác của staff và các sự kiện nhạy cảm của người dùng."
      icon={<IconHistory size={20} />}
      gap="Chưa có API đọc nhật ký cho admin, và bảng nhật ký chưa chống sửa/xoá. Cần làm cả hai trước khi dùng thật."
    />
  );
}
