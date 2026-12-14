# Create a Quartus project for one design and run: synthesis, fit, timing, power.
# Called by run_quartus.sh:  quartus_sh -t run_quartus.tcl <name> <path to .sv>
load_package flow

set name [lindex $argv 0]
set rtl  [lindex $argv 1]

project_new $name -overwrite
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEMA5F31C6          ;# DE1-SoC part, fastest Lite speed grade
set_global_assignment -name TOP_LEVEL_ENTITY fir4rca_u
set_global_assignment -name SYSTEMVERILOG_FILE $rtl
set_global_assignment -name SDC_FILE ../../fir4.sdc
# keep pins out of the timing/area picture: data I/O become internal "virtual" pins
set_instance_assignment -name VIRTUAL_PIN ON -to a[*]
set_instance_assignment -name VIRTUAL_PIN ON -to s[*]
set_instance_assignment -name VIRTUAL_PIN ON -to reset
# power: default vectorless estimate (12.5% toggle rate), same for every design
set_global_assignment -name POWER_DEFAULT_TOGGLE_RATE 12.5%
set_global_assignment -name POWER_PRESET_COOLING_SOLUTION "NO HEAT SINK WITH STILL AIR"

execute_module -tool map
execute_module -tool fit
execute_module -tool sta
execute_module -tool pow
project_close
