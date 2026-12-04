import { appleAppSiteAssociation } from "@/lib/app-links";

export const dynamic = "force-static";

/** Served as JSON without a file extension, as Apple requires. */
export function GET() {
  return Response.json(appleAppSiteAssociation());
}
