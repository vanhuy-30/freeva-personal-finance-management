import { IconFile } from "../../icons";
import { ComingSoon } from "../../ui";

export const metadata = { title: "Nội dung · Freeva Admin" };

// WA-P2-105 · board AdContent.dc.html. FAQ and legal texts are still written in the app.
export default function ContentPage() {
  return (
    <ComingSoon
      title="Nội dung"
      subtitle="Câu hỏi thường gặp và văn bản pháp lý hiển thị trong app và trên web."
      icon={<IconFile size={20} />}
      gap="Nội dung FAQ và văn bản pháp lý hiện viết cứng trong app. Cần API lưu nội dung có phiên bản (ghi chú trong WA-P7-E01)."
    />
  );
}
