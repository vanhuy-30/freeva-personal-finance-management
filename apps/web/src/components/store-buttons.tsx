import { site } from "@/lib/site";
import { Icon, type IconName } from "./icon";

/** App Store / Google Play buttons. Until the apps are published they are inert and carry a "Sắp ra mắt" tag. */
export function StoreButtons({ onBlue = false }: { onBlue?: boolean }) {
  const btn = (icon: IconName, label: string, href: string | null, kind: "primary" | "secondary") => {
    const className = `store-btn ${kind}${onBlue ? " on-blue" : ""}`;
    const inner = (
      <>
        <Icon name={icon} size={20} />
        {label}
      </>
    );
    return href ? (
      <a href={href} className={className} target="_blank" rel="noopener noreferrer">
        {inner}
      </a>
    ) : (
      <span className={className} aria-disabled="true">
        {inner}
        <span className="store-soon">Sắp ra mắt</span>
      </span>
    );
  };
  return (
    <div className="store">
      {btn("phone", "Tải cho iPhone", site.appStoreUrl, "primary")}
      {btn("play", "Tải cho Android", site.playStoreUrl, "secondary")}
    </div>
  );
}
