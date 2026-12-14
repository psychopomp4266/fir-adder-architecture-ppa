# Timing constraints for the Quartus (FPGA) cross-check.
# Same clock as the DC flow: 0.5 ns (2 GHz). On an FPGA this is unreachable, so slack is
# negative for every design; Fmax is the meaningful number. I/O are virtual pins, so only
# flop-to-flop paths (ar..dr -> s) are timed, like the DC critical path.
create_clock -name clk -period 0.5 [get_ports clk]
derive_clock_uncertainty
