import { apiBase } from "./site";

export type ApiResult = { status: number; body: Record<string, unknown> | null };

/**
 * POST to the Freeva API from the browser. No cookies, no referrer: the only secret is the
 * emailed token in the body. Network failures come back as status 0.
 */
export async function postApi(path: string, body: unknown): Promise<ApiResult> {
  try {
    const res = await fetch(`${apiBase}/api${path}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
      cache: "no-store",
      credentials: "omit",
      referrerPolicy: "no-referrer",
    });
    const text = await res.text();
    let parsed: Record<string, unknown> | null = null;
    try {
      parsed = text ? (JSON.parse(text) as Record<string, unknown>) : null;
    } catch {
      parsed = null;
    }
    return { status: res.status, body: parsed };
  } catch {
    return { status: 0, body: null };
  }
}
