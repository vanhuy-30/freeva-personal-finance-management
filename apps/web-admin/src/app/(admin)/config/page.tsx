import { redirect } from "next/navigation";
import { staffFetch } from "../../../lib/staff_api";
import { GapNote, PageHeader } from "../../ui";
import type { AdminAppConfig } from "./app_config_actions";
import { AppConfigPanel } from "./app_config_panel";

export const metadata = { title: "Cờ và cấu hình · Freeva Admin" };

const TITLE = "Cờ và cấu hình";
const SUBTITLE = "Sửa số và bật tắt tính năng cho app, không cần ra bản mới.";

// WA-P5-001, restyled in WA-P2-105 · boards AdConfig.dc.html + AdConfigEdit.dc.html.
export default async function AppConfigPage() {
  const response = await staffFetch("/api/admin/app-config");
  if (response?.status === 401) redirect("/login");
  const data = response?.ok ? ((await response.json().catch(() => null)) as AdminAppConfig | null) : null;

  if (!data) {
    return (
      <>
        <PageHeader title={TITLE} subtitle={SUBTITLE} />
        <GapNote>
          {response ? "Máy chủ chưa trả được cấu hình. Thử tải lại trang sau nhé." : "Không kết nối được máy chủ. Thử tải lại trang sau nhé."}
        </GapNote>
      </>
    );
  }

  return <AppConfigPanel title={TITLE} subtitle={SUBTITLE} initial={data} />;
}
