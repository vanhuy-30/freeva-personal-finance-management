"use server";

import { revalidatePath } from "next/cache";
import { endStaffSession, staffFetch } from "../../../lib/staff_api";

// WA-P7-E01: "Đánh dấu đã xử lý" on Góp ý. The API audits the change.

export type HandledResult = { status: "ok" } | { status: "error"; message: string };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export async function setFeedbackHandled(id: string, handled: boolean): Promise<HandledResult> {
  if (!UUID.test(id)) return { status: "error", message: "Mã góp ý không hợp lệ." };
  const response = await staffFetch(`/api/admin/feedback/${id}/handled`, { method: handled ? "PUT" : "DELETE" });
  if (!response) return { status: "error", message: "Không kết nối được máy chủ. Thử lại sau nhé." };
  if (response.status === 401) await endStaffSession();
  if (response.status === 404) return { status: "error", message: "Góp ý này không còn nữa." };
  if (!response.ok) return { status: "error", message: "Chưa làm được. Thử lại sau nhé." };
  revalidatePath("/feedback");
  revalidatePath("/audit");
  return { status: "ok" };
}
