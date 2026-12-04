import { NextResponse, type NextRequest } from "next/server";
import { STAFF_COOKIE } from "./lib/staff_session";

// WA-P2-105: without a session cookie every admin page goes to /login. This is only the page
// gate; the API checks the staff token on every call and stays the security boundary.
export function proxy(request: NextRequest) {
  if (request.cookies.has(STAFF_COOKIE)) return NextResponse.next();
  return NextResponse.redirect(new URL("/login", request.url));
}

export const config = {
  matcher: ["/((?!login|_next/static|_next/image|icon.png|favicon.ico|monitoring).*)"],
};
