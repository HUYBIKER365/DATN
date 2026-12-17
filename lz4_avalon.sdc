# Standalone IP budget only. For the board use GHRD clocks/PLL constraints.
create_clock -name clk100 -period 10.000 [get_ports clk]
set_input_delay -clock clk100 -max 1.0 [remove_from_collection [all_inputs] [get_ports clk]]
set_input_delay -clock clk100 -min 0.0 [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay -clock clk100 -max 1.0 [all_outputs]
set_output_delay -clock clk100 -min 0.0 [all_outputs]
derive_clock_uncertainty
