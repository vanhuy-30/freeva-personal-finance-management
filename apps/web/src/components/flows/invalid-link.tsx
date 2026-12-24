import { LinkCard, LinkText } from "../link/link-card";

export function InvalidLink({ title, text }: { title: string; text: string }) {
  return (
    <LinkCard tone="amber" icon="clock" title={title}>
      <LinkText>{text}</LinkText>
    </LinkCard>
  );
}
