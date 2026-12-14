#!/bin/bash
# Simulate one design with the self-checking testbench in ModelSim (Intel Starter Edition).
# Usage (from the project root):   ./sim/run_sim.sh rtl/fir4rca_u.sv
# The design's module must be named fir4rca_u (the testbench instantiates that name).

RTL=${1:-rtl/fir4rca_u.sv}
MODELSIM=/c/intelFPGA_lite/20.1/modelsim_ase/win32aloem   # change if installed elsewhere

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT/sim" || exit 1
rm -f sim.log

"$MODELSIM/vlib" work > /dev/null
"$MODELSIM/vlog" -sv "../$RTL" ../tb/project_tb2_u.sv || exit 1
"$MODELSIM/vsim" -c project_tb2_u -do "run -all; quit -f" | tee sim.log
grep -q "TEST PASSED" sim.log
