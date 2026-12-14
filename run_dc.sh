#!/bin/bash
# Run Design Compiler on ieng6 for one design and copy the reports back.
# Usage (from the project root):   ./run_dc.sh <name> <rtl file>
#   e.g.                           ./run_dc.sh reference rtl/fir4rca_u.sv
#
# What it does (same steps as the lab handout, just automated):
#   1. on ieng6: copy the course's run_dc_setup_reference/ to ~/lab3/<name>/ (unchanged)
#   2. replace the .sv in ~/lab3/<name>/rtl/ with our design file
#   3. run  dc_shell -f run_dc.tcl  there (takes ~2-3 min)
#   4. copy log/*.rpt and dc_run.log back into results/<name>/
#
# Requirements: SSH key login to ieng6-ece (see README). The module inside the .sv
# must be named fir4rca_u, because run_dc.tcl and the .sdc use that name.

NAME=$1
RTL=$2
if [ -z "$NAME" ] || [ ! -f "$RTL" ]; then
  echo "usage: ./run_dc.sh <name> <rtl file>"; exit 1
fi

HOST=ieng6-ece                       # alias in ~/.ssh/config -> ieng6-ece-19.ucsd.edu
SETUP=/home/linux/ieng6/ECE260A_FA26_001/public/lab3_setup/run_dc_setup_reference
DC_MODULE=design-compiler-Q2019.12   # the default "design-compiler" module (2013) is broken
RUN_DIR=lab3/$NAME                   # relative to home on ieng6

echo ">> [1/4] preparing ~/$RUN_DIR on $HOST"
ssh $HOST "rm -rf ~/$RUN_DIR && mkdir -p ~/lab3 && cp -r $SETUP ~/$RUN_DIR && rm -f ~/$RUN_DIR/rtl/*.sv" || exit 1

echo ">> [2/4] uploading $RTL"
scp -q "$RTL" "$HOST:$RUN_DIR/rtl/" || exit 1

echo ">> [3/4] running dc_shell (2-3 min)..."
ssh $HOST "bash -lc 'module load $DC_MODULE && cd ~/$RUN_DIR && dc_shell -f run_dc.tcl > dc_run.log 2>&1'" 2>/dev/null

echo ">> [4/4] copying reports to results/$NAME/"
mkdir -p "results/$NAME"
scp -q "$HOST:$RUN_DIR/log/*.rpt" "$HOST:$RUN_DIR/dc_run.log" "results/$NAME/" || exit 1

# quick summary
cd "results/$NAME"
grep -q "run_dc.tcl completed successfully" dc_run.log || echo "!! DC did not complete - check results/$NAME/dc_run.log"
grep -q '^\* ERROR!!!!' dc_run.log && echo "!! DC reports UNMAPPED logic - check dc_run.log"
echo "---------------- $NAME ----------------"
grep -E "Critical Path Slack|Critical Path Length|Levels of Logic" *_qor.rpt
grep -E "Combinational Cell Count|Combinational Area|Design Area" *_qor.rpt
grep -E "Total Dynamic Power|Cell Leakage Power" *_power.rpt
grep -E "^Total +[0-9]" *_power.rpt
