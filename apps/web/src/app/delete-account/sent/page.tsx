import type { Metadata } from "next";
import { DeleteSent } from "@/components/flows/delete-sent";
import { LinkShell } from "@/components/link/link-card";

export const metadata: Metadata = { title: "Kiểm tra email", robots: { index: false, follow: false } };

export default function DeleteSentPage() {
  return (
    <LinkShell>
      <DeleteSent />
    </LinkShell>
  );
}
