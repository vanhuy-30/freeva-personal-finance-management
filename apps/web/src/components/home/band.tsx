import { BandPause } from "./band-pause";

type Tone = "blue" | "cyan" | "violet" | "income";

const CHIPS: [name: string, amount: string, tone: Tone][] = [
  ["Cà phê", "−29.000", "cyan"],
  ["Ăn trưa", "−55.000", "violet"],
  ["Đi chợ", "−186.000", "cyan"],
  ["Xăng xe", "−80.000", "blue"],
  ["Tiền điện", "−742.000", "cyan"],
  ["Lương", "+15.000.000", "income"],
  ["Tiền nhà", "−4.500.000", "blue"],
  ["Học phí", "−1.200.000", "violet"],
  ["Thưởng", "+2.000.000", "income"],
  ["Sửa xe", "−350.000", "cyan"],
];

function Lane({ chips, reverse = false }: { chips: typeof CHIPS; reverse?: boolean }) {
  // The reversed lane repeats the same chips, so screen readers skip it.
  return (
    <div className="lane" aria-hidden={reverse ? true : undefined}>
      <div className={`lane-track${reverse ? " rev" : ""}`}>
        {[0, 1].map((copy) => (
          <div key={copy} className="lane-set" aria-hidden={copy === 1 ? true : undefined}>
            {chips.map(([name, amount, tone]) => (
              <span key={name} className={`chip ${tone}`}>
                <span className="chip-dot" />
                <span className="chip-name">{name}</span>
                <span className="num chip-amount">{amount}</span>
              </span>
            ))}
          </div>
        ))}
      </div>
    </div>
  );
}

/** Two lanes of sample income and spending chips scrolling in opposite directions; the button or hover pauses them. */
export function Band() {
  return (
    <section className="band" aria-label="Ví dụ các khoản thu chi">
      <Lane chips={CHIPS} />
      <Lane chips={[...CHIPS].reverse()} reverse />
      <BandPause />
    </section>
  );
}
