import { LinkCard, LinkText } from "../link/link-card";

export function InvalidLink({ hint }: { hint: string }) {
  return (
    <LinkCard tone="amber" icon="clock" title="Link không hợp lệ">
      <LinkText>Link bị thiếu hoặc không đúng. Hãy mở lại link trong email, {hint}</LinkText>
    </LinkCard>
  );
}
