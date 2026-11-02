set PERIOD 1.0
set CONSTRAINT [expr {$PERIOD * 0.10}]

# === Definición del clock ===
create_clock -period $PERIOD -name i_clk [get_ports i_clk]

# Input/output delays maximos para setup y minimos para hold.
set DATA_INPUTS [remove_from_collection [all_inputs] [get_ports i_clk]]
set_input_delay -clock i_clk -max $CONSTRAINT $DATA_INPUTS
set_input_delay -clock i_clk -min 0.0 $DATA_INPUTS
set_output_delay -clock i_clk -max $CONSTRAINT [all_outputs]
set_output_delay -clock i_clk -min 0.0 [all_outputs]

set_input_transition 0.05 $DATA_INPUTS
set_clock_transition 0.05 [get_clocks i_clk]

set_max_transition 0.15 [current_design]
set_max_fanout 8 [current_design]
set_load 0.02 [all_outputs]
