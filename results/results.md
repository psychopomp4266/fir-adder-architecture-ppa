# Results

## ASIC: Synopsys Design Compiler, 65 nm standard-cell library, 0.5 ns clock target

The standard-cell library is provided by the course under a foundry NDA, so the raw reports and absolute
area, power and timing values are not published here. Everything below is **relative to the reference design A**,
from the same synthesis script and constraints for every design.

| Change vs reference (A) | B Cascade 3 RCA | C Behavioral `+` | D CSA + ripple | E CSA + Kogge-Stone | **F 4:2 + Kogge-Stone** | G CSA + Brent-Kung |
|---|---|---|---|---|---|---|
| Worst negative slack | much worse | worse | same | same | **better (the only design to improve)** | same |
| Total power | +1.0% | −13.0% | −2.7% | **−7.1%** | −4.3% | −2.7% |
| Combinational power | +19.1% | −36.3% | −11.0% | **−22.8%** | −13.1% | −11.0% |
| Leakage | −2.3% | −39.2% | −15.6% | **−26.0%** | −19.1% | −15.6% |
| Combinational area | +2.7% | −48.3% | −25.6% | **−35.4%** | −28.4% | −25.6% |
| Combinational cells | +4.5% | −53.9% | −27.5% | **−34.5%** | −31.9% | −27.5% |
| Total cell area | +0.7% | −38.4% | −19.5% | **−27.5%** | −22.1% | −19.5% |
| Levels of logic (A = 21) | 26 | 11 | 10 | 9 | 10 | 10 |

The registers are identical in every design; only the combinational adder changes.

**Proposed design: F**, the only architecture that improves worst negative slack, with 22.1% less area and 4.3% less
power. **E** is the lower-power alternative. No design meets 0.5 ns.

**G produced the same circuit as D.** `compile_ultra` re-optimizes the flattened final adder, so the ripple and
Brent-Kung versions end up as the same gates. A separate run with a plain `compile` (same script otherwise) keeps
them apart: D 32 levels of logic vs G 13. The RTL describes different circuits; `compile_ultra` makes them converge.

---

## FPGA cross-check: Intel Quartus Prime Lite 20.1, Cyclone V 5CSEMA5F31C6, same 0.5 ns clock

Reports: `results/quartus/<design>/`. I/O are virtual pins (only flop-to-flop paths are timed). Power is vectorless,
12.5% toggle, at the 2 GHz constraint frequency, so absolute dynamic power is inflated: compare relative values only.

| Metric (Slow 1100 mV 85 °C model) | A Reference | C Behavioral `+` | E CSA + KS | F 4:2 + KS (proposed) |
|---|---|---|---|---|
| **Fmax (MHz)** | 48.9 | **247.0** | 194.6 | 208.2 |
| ALMs | 173 | **44** | 102 | 91 |
| Combinational ALUTs | 308 | **37** | 134 | 127 |
| Registers | 82 | 82 | 82 | 82 |
| Core dynamic power (mW) | 31.13 | **9.99** | 24.24 | 16.73 |

| F vs A (FPGA) | F vs E (FPGA) |
|---|---|
| Fmax 4.3× (48.9 → 208.2 MHz) | Fmax +7.0% |
| ALMs −47.4% | ALMs −10.8% |
| Core dynamic power −46.3% | Core dynamic power −31.0% |

Findings:
- **The ranking F > E > A holds on the FPGA too**, which supports choosing F.
- The reference is very slow on the FPGA (49 MHz): its bit-level ripple loop is split into many short carry-chain
  fragments, so the worst path keeps alternating between carry chain, LUT and routing.
- C (plain `+`) is the best FPGA design but was slower than A on the ASIC flow: Quartus maps `+` onto the hard
  carry chain. **Architecture rankings depend on the target technology.**
