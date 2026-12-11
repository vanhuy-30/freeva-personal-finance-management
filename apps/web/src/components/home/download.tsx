import { StoreButtons } from "../store-buttons";

/** Closing block; the store buttons stay inert until the apps are published. */
export function Download() {
  return (
    <section id="download" className="download anchor">
      <div className="wrap">
        <div className="download-box" data-reveal>
          <h2>Freeva sắp có trên iPhone và Android</h2>
          <p>Khi app lên cửa hàng, hai nút này sẽ dẫn thẳng tới trang tải.</p>
          <StoreButtons onBlue />
        </div>
      </div>
    </section>
  );
}
