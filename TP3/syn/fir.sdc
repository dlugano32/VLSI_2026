set PERIOD 1.2

# Tiempos relativos al periodo para mantener el mismo criterio en el barrido.
set IO_DELAY_MAX     [expr {$PERIOD * 0.10}]
set IO_DELAY_MIN     [expr {$PERIOD * 0.00}]
set INPUT_TRANSITION [expr {$PERIOD * 0.05}]
set CLOCK_TRANSITION [expr {$PERIOD * 0.05}]
set MAX_TRANSITION   [expr {$PERIOD * 0.15}]

# === Definición del clock ===
create_clock -period $PERIOD -name i_clk [get_ports i_clk]

# Input/output delays maximos para setup y minimos para hold.
set DATA_INPUTS [remove_from_collection [all_inputs] [get_ports i_clk]]
set_input_delay -clock i_clk -max $IO_DELAY_MAX $DATA_INPUTS
set_input_delay -clock i_clk -min $IO_DELAY_MIN $DATA_INPUTS
set_output_delay -clock i_clk -max $IO_DELAY_MAX [all_outputs]
set_output_delay -clock i_clk -min $IO_DELAY_MIN [all_outputs]

set_input_transition $INPUT_TRANSITION $DATA_INPUTS
set_clock_transition $CLOCK_TRANSITION [get_clocks i_clk]

set_max_transition $MAX_TRANSITION [current_design]

# Restricciones no temporales: fanout (cantidad) y carga (capacitancia).
set_max_fanout 16 [current_design]
set_load 0.02 [all_outputs]
