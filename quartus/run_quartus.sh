#!/bin/bash
# FPGA cross-check: run one design through Quartus Prime Lite (Cyclone V) locally.
# Usage (from the project root):   ./quartus/run_quartus.sh <name> <rtl file>
#   e.g.                           ./quartus/run_quartus.sh reference rtl/fir4rca_u.sv
# Build files go to quartus/build/<name>/ (git-ignored); summaries to results/quartus/<name>/.

NAME=$1
RTL=$2
if [ -z "$NAME" ] || [ ! -f "$RTL" ]; then
  echo "usage: ./quartus/run_quartus.sh <name> <rtl file>"; exit 1
fi
QBIN=/c/intelFPGA_lite/20.1/quartus/bin64              # change if installed elsewhere
ROOT=$(cd "$(dirname "$0")/.." && pwd)

mkdir -p "$ROOT/quartus/build/$NAME" && cd "$ROOT/quartus/build/$NAME" || exit 1
echo ">> running Quartus for $NAME (map, fit, sta, pow)..."
"$QBIN/quartus_sh" -t ../../run_quartus.tcl "$NAME" "$ROOT/$RTL" > quartus.log 2>&1
if ! grep -q "Quartus Prime Power Analyzer was successful" quartus.log; then
  echo "!! Quartus failed - see quartus/build/$NAME/quartus.log"; exit 1
fi

OUT="$ROOT/results/quartus/$NAME"
mkdir -p "$OUT"
cp $NAME.fit.summary "$OUT/fit_summary.txt"
cp $NAME.pow.summary "$OUT/power_summary.txt"
grep -m3 -E "ALMs needed \[|Combinational ALUT usage for logic|Total LABs" $NAME.fit.rpt >> "$OUT/fit_summary.txt"
# timing: Fmax + setup summary for every corner model
sed -n '/; Slow 1100mV 85C Model Fmax Summary/,/^$/p;
        /; Slow 1100mV 85C Model Setup Summary/,/^$/p;
        /; Fast 1100mV 0C Model Setup Summary/,/^$/p' $NAME.sta.rpt > "$OUT/timing_summary.txt"
echo "---------------- $NAME ----------------"
cat "$OUT/timing_summary.txt" | grep -E "MHz|clk"
grep -hE "ALMs needed \[|Combinational ALUT usage for logic|Total registers|Total Thermal|Core Dynamic|Core Static" "$OUT/fit_summary.txt" "$OUT/power_summary.txt"
