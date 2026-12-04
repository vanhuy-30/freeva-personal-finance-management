import type { CSSProperties } from "react";
import { site } from "@/lib/site";
import { Icon, type IconName } from "./icon";

type Props = { center?: boolean; full?: boolean; onBlue?: boolean };

/** App Store / Google Play buttons. Until the apps are published they are inert and say "Sắp ra mắt". */
export function StoreButtons({ center = false, full = false, onBlue = false }: Props) {
  const primary: CSSProperties = onBlue
    ? { background: "var(--web-white)", color: "var(--web-ink)" }
    : { background: "var(--color-action-ink)", color: "var(--web-white)" };
  const secondary: CSSProperties = onBlue
    ? { background: "color-mix(in srgb, var(--web-white) 14%, transparent)", color: "var(--web-white)", border: "1px solid color-mix(in srgb, var(--web-white) 45%, transparent)" }
    : { background: "var(--web-white)", color: "var(--web-ink)", border: "1px solid var(--web-line)" };
  const btn = (icon: IconName, label: string, href: string | null, style: CSSProperties) => {
    const common: CSSProperties = {
      ...(full ? { width: "100%", justifyContent: "center" } : {}),
      height: 56,
      padding: "0 26px 0 22px",
      borderRadius: 999,
      display: "flex",
      alignItems: "center",
      gap: 10,
      textDecoration: "none",
      fontSize: 16,
      fontWeight: 600,
      ...style,
    };
    return href ? (
      <a href={href} style={common} target="_blank" rel="noopener noreferrer">
        <Icon name={icon} size={20} />
        {label}
      </a>
    ) : (
      <span style={common} aria-disabled="true" title="Sắp ra mắt">
        <Icon name={icon} size={20} />
        {label}
      </span>
    );
  };
  return (
    <div style={{ ...(full ? { width: "100%" } : {}), display: "flex", flexDirection: full ? "column" : "row", flexWrap: "wrap", gap: 12, justifyContent: center ? "center" : "flex-start" }}>
      {btn("phone", "Tải cho iPhone", site.appStoreUrl, primary)}
      {btn("play", "Tải cho Android", site.playStoreUrl, secondary)}
    </div>
  );
}
