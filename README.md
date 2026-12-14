# Adder Architecture PPA Study: 4-Tap FIR Filter in TSMC 65 nm

**UC San Diego · ECE 260A (VLSI Digital System Algorithms and Architectures) · Fall 2026**
Team: Kshitij Kanade, Aashman Chalishazar

A 4-tap, 16-bit unsigned averaging FIR filter, implemented with seven different adder architectures and
compared for **power, performance and area (PPA)** at a 0.5 ns (2 GHz) clock target. Each design was synthesized
with **Synopsys Design Compiler** in **TSMC 65 nm** (worst-case corner) and cross-checked on an **Intel Cyclone V
FPGA** with Quartus Prime.

## Headline result

The proposed design **F (4:2 compressor + Kogge-Stone)** against the ripple-carry reference:

| | ASIC (DC, TSMC 65 nm) | FPGA (Quartus, Cyclone V) |
|---|---|---|
| Timing | **better worst negative slack** (the only design to improve on the reference) | Fmax 48.9 → **208.2 MHz (4.3×)** |
| Area | total cell area **−22.1%** | ALMs **−47.4%** |
| Power | total power **−4.3%** | core dynamic power **−46.3%** |

No design meets 0.5 ns. The 65 nm standard-cell library is under a foundry NDA, so ASIC results are published
only as changes relative to the reference; raw reports and the full report are available on request. Details: [`results/results.md`](results/results.md).

## The seven architectures

| ID | Architecture | RTL |
|---|---|---|
| A | Reference: two ripple-carry adders + final add (course design) | [`rtl/fir4rca_u.sv`](rtl/fir4rca_u.sv) |
| B | Cascade of three ripple-carry adders | [`rtl/b_cascade.sv`](rtl/b_cascade.sv) |
| C | Behavioral `+` (tool chooses) | [`rtl/c_behavioral.sv`](rtl/c_behavioral.sv) |
| D | Carry-save rows + ripple final adder | [`rtl/d_csa_rca.sv`](rtl/d_csa_rca.sv) |
| E | Carry-save rows + Kogge-Stone final adder | [`rtl/e_csa_ks.sv`](rtl/e_csa_ks.sv) |
| **F** | **4:2 compressor + Kogge-Stone final adder (proposed)** | [`rtl/f_c42_ks.sv`](rtl/f_c42_ks.sv) |
| G | Carry-save rows + Brent-Kung final adder | [`rtl/g_csa_bk.sv`](rtl/g_csa_bk.sv) |

![Architecture of F](report_figs/fig1_arch.png)

## Findings

- **F gives the best timing** and a large area saving over the reference; E is the low-power alternative (−7.1% power, −27.5% area).
- **The synthesis tool can erase architectural differences.** D and G produced identical gates: `compile_ultra`
  re-optimizes the flattened final adder, so ripple and Brent-Kung converge. A controlled experiment with a plain
  `compile` shows the RTL really describes different circuits (32 vs 13 logic levels),
  see [`results/compile_experiment/`](results/compile_experiment/).
- **Rankings depend on the target technology.** The behavioral `+` (C) is the best FPGA design, because Quartus maps
  it onto the hard carry chain, but it was slower than the reference on the ASIC flow. F > E > A holds on both.

## Verification

Every design passed a self-checking testbench (the course testbench extended with an error counter, corner vectors
and random vectors): **223/223 vectors**, and the prefix-adder designs also passed **100,000 random vectors**.
A deliberately broken adder fails all 223, which shows the checker works.

## My contribution (Kshitij Kanade)

- RTL for designs **B, C, F and G**, including the proposed 4:2 compressor + Kogge-Stone design (F)
- **Design Compiler synthesis** on the UCSD ieng6 servers
- The **FPGA cross-check** in Quartus Prime
- Report sections 4–5

Aashman Chalishazar wrote the RTL for D and E, the self-checking testbench and ModelSim verification, the results
analysis and figures, and report sections 1–3 and 6–8.

## Repository contents

| Path | What |
|---|---|
| `rtl/` | The reference (A) and designs B–G, one `.sv` per architecture; the module is always `fir4rca_u` |
| `tb/project_tb2_u.sv` | The course testbench, extended to be self-checking (error count, corner cases, random vectors, PASS/FAIL) |
| `results/` | [`results.md`](results/results.md): ASIC results relative to the reference, and the Quartus (FPGA) summaries |
| `run_dc.sh` | Runs Design Compiler on ieng6 for one design and copies the reports back |
| `quartus/` | Scripts and constraints for the FPGA cross-check |
| `sim/run_sim.sh` | ModelSim run script |
| `report_figs/` | Architecture figure of design F |
| `reference/` | Course-provided files: lab handout, reference designs and testbenches |

Simulation runs locally with `./sim/run_sim.sh rtl/f_c42_ks.sv`. Synthesis needs the course's Design Compiler setup
and TSMC 65 nm library on the UCSD ieng6 servers, so `run_dc.sh` documents that flow rather than running elsewhere.

## Tools

SystemVerilog · Synopsys Design Compiler Q-2019.12 (`compile_ultra`) · TSMC 65 nm standard cells ·
ModelSim (Intel Starter Edition) · Intel Quartus Prime Lite 20.1 (Cyclone V 5CSEMA5F31C6)
