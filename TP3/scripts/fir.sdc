#-------------------------------------------------------------------------------
# 1. PARAMETROS
#-------------------------------------------------------------------------------
set PERIOD      1.5
set CLK_NAME    i_clk
set CLK_PORT    i_clk
set RST_PORT    i_rst

# Todo lo demas es un porcentaje del periodo, asi escala solo.
set IO_MARGIN   [expr {$PERIOD * 0.10}]          ;# 10% para el mundo externo
set UNCERT_SU   [expr {$PERIOD * 0.05}]          ;# 5%  jitter + skew (setup)
set UNCERT_HD   0.020                            ;# 20 ps, absoluto (hold)
set TRAN_IN     [expr {$PERIOD * 0.03}]          ;# slew de entrada
set MAX_TRAN    [expr {$PERIOD * 0.08}]          ;# slew maximo interno
set MAX_FANOUT  16
set MAX_CAP     0.050                            ;# pF
set OUT_LOAD    0.020                            ;# pF, carga que ve la salida

#-------------------------------------------------------------------------------
# 2. RELOJ
#-------------------------------------------------------------------------------
create_clock -name $CLK_NAME -period $PERIOD [get_ports $CLK_PORT]

# Jitter del PLL mas el skew que el arbol de reloj va a introducir.
# SIN ESTO la STA de sintesis te da slack positivo y la GLS te falla.
set_clock_uncertainty -setup $UNCERT_SU [get_clocks $CLK_NAME]
set_clock_uncertainty -hold  $UNCERT_HD [get_clocks $CLK_NAME]

# En sintesis el reloj es ideal, asi que le damos un slew representativo.
# En PnR, despues de CTS, esto se reemplaza por set_propagated_clock.
set_clock_transition $TRAN_IN [get_clocks $CLK_NAME]

# El reloj no se toca: no se bufferea como dato ni se optimiza.
set_ideal_network -no_propagate [get_ports $CLK_PORT]

#-------------------------------------------------------------------------------
# 3. ENTORNO: timing de entradas y salidas
#-------------------------------------------------------------------------------
set DATA_INPUTS [remove_from_collection [all_inputs] [get_ports $CLK_PORT]]

# -max  : el dato mas tarde que puede llegar      -> setup
# -min  : el dato mas temprano que puede llegar   -> hold
set_input_delay  -clock $CLK_NAME -max $IO_MARGIN $DATA_INPUTS
set_input_delay  -clock $CLK_NAME -min 0.0        $DATA_INPUTS
set_output_delay -clock $CLK_NAME -max $IO_MARGIN [all_outputs]
set_output_delay -clock $CLK_NAME -min 0.0        [all_outputs]

# Que tan rapido conmutan las entradas.
# Alternativa mas realista si tenes la celda: set_driving_cell.
set_input_transition $TRAN_IN $DATA_INPUTS
# set_driving_cell -lib_cell SAEDHVT14_BUF_1 -pin X $DATA_INPUTS

# Que carga ve cada salida del bloque.
set_load $OUT_LOAD [all_outputs]

set_max_transition  $MAX_TRAN   [current_design]
set_max_fanout      $MAX_FANOUT [current_design]
set_max_capacitance $MAX_CAP    [current_design]

set_ideal_network [get_ports $RST_PORT]
set_max_fanout 32 [get_ports $RST_PORT]