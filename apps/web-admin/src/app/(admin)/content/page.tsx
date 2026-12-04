import { redirect } from "next/navigation";
import type { FaqItem } from "../../../lib/faq_admin";
import { staffFetch } from "../../../lib/staff_api";
import { CardTitle, Chip, GapNote, PageHeader } from "../../ui";
import { FaqEditor } from "./faq_editor";
import { LEGAL_DOCS, LEGAL_FINAL, readLegalMeta } from "./legal_docs";

export const metadata = { title: "Nội dung · Freeva Admin" };

// WA-P7-E01 · board AdContent.dc.html. FAQ from /api/admin/faq (one list for the app, Hỏi đáp
// and the web home page). Legal texts are read-only here: they are edited in docs/legal.
export default async function ContentPage() {
  const [response, legal] = await Promise.all([
    staffFetch("/api/admin/faq"),
    Promise.all(LEGAL_DOCS.map(async (doc) => ({ ...doc, ...(await readLegalMeta(doc.file)) }))),
  ]);
  if (response?.status === 401) redirect("/login");
  const data = response?.ok ? ((await response.json().catch(() => null)) as { items: FaqItem[] } | null) : null;

  return (
    <>
      <PageHeader title="Nội dung" subtitle="Câu hỏi thường gặp và văn bản pháp lý hiển thị trong app và trên web." />
      {data ? (
        <FaqEditor initial={data.items} />
      ) : (
        <GapNote>{response ? "Máy chủ chưa trả được câu hỏi. Thử tải lại trang sau nhé." : "Không kết nối được máy chủ. Thử tải lại trang sau nhé."}</GapNote>
      )}
      <section className="ad-card" style={{ padding: "20px 8px 8px 8px", overflowX: "auto" }}>
        <div style={{ padding: "0 16px" }}>
          <CardTitle>Điều khoản và chính sách</CardTitle>
        </div>
        <table className="ad-table">
          <thead>
            <tr>
              <th>Văn bản</th>
              <th>Phiên bản</th>
              <th>Hiệu lực</th>
              <th>Trạng thái</th>
            </tr>
          </thead>
          <tbody>
            {legal.map((doc) => (
              <tr key={doc.file}>
                <td style={{ fontWeight: 600 }}>{doc.title}</td>
                <td className="num">{doc.version ?? "—"}</td>
                <td className="num">{doc.effective ?? "—"}</td>
                <td>{LEGAL_FINAL ? <Chip tone="success">Đang hiệu lực</Chip> : <Chip tone="warning">Chờ luật sư</Chip>}</td>
              </tr>
            ))}
          </tbody>
        </table>
        <p style={{ margin: 0, padding: "12px 16px 8px 16px", fontSize: 13, lineHeight: "19px", color: "var(--color-text-secondary)" }}>
          Văn bản pháp lý được sửa và rà cùng luật sư trước khi đăng, không sửa ở đây.
        </p>
      </section>
    </>
  );
}
