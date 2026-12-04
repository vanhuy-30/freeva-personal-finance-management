"use server";

import { revalidatePath } from "next/cache";
import { faqBody, type FaqInput, type FaqItem } from "../../../lib/faq_admin";
import { endStaffSession, staffFetch } from "../../../lib/staff_api";

// WA-P7-E01: Nội dung saves. The API checks everything again and audits each change.

export type FaqResult =
  | { status: "ok"; item?: FaqItem; items?: FaqItem[] }
  | { status: "error"; message: string };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

async function call(path: string, method: string, body?: unknown): Promise<FaqResult> {
  const response = await staffFetch(`/api/admin/faq${path}`, {
    method,
    headers: body === undefined ? {} : { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!response) return { status: "error", message: "Không kết nối được máy chủ. Thử lại sau nhé." };
  if (response.status === 401) await endStaffSession();
  if (response.status === 404) return { status: "error", message: "Câu hỏi này không còn nữa. Tải lại trang nhé." };
  if (response.status === 400 && path === "/order") return { status: "error", message: "Danh sách vừa đổi ở nơi khác. Tải lại trang nhé." };
  if (!response.ok) return { status: "error", message: "Chưa lưu được. Kiểm tra lại nội dung rồi thử lần nữa nhé." };
  revalidatePath("/content");
  revalidatePath("/audit");
  if (response.status === 204) return { status: "ok" };
  const json = (await response.json().catch(() => null)) as (FaqItem & { items?: FaqItem[] }) | null;
  if (!json) return { status: "error", message: "Chưa lưu được. Thử lại sau nhé." };
  return json.items ? { status: "ok", items: json.items } : { status: "ok", item: json };
}

export async function saveFaq(id: string | null, input: FaqInput, published: boolean): Promise<FaqResult> {
  if (id !== null && !UUID.test(id)) return { status: "error", message: "Mã câu hỏi không hợp lệ." };
  return call(id ? `/${id}` : "", id ? "PUT" : "POST", faqBody(input, published));
}

export async function deleteFaq(id: string): Promise<FaqResult> {
  if (!UUID.test(id)) return { status: "error", message: "Mã câu hỏi không hợp lệ." };
  return call(`/${id}`, "DELETE");
}

export async function reorderFaq(ids: string[]): Promise<FaqResult> {
  if (!ids.every((id) => UUID.test(id))) return { status: "error", message: "Mã câu hỏi không hợp lệ." };
  return call("/order", "PUT", { ids });
}
