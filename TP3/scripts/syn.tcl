###############################################################################
# syn.tcl  --  Sintesis de top en SAED14 (Synopsys, compile_fusion):
#   - 4 flavors de celda como ref_libs (HVT/RVT/LVT/SLVT) + clock gating
#   - unico corner celda+parasitic: slow(ss+Cmax) para setup y hold
###############################################################################

# Configuracion de la corrida. Mantener iguales al comparar arquitecturas.
set EXERCISE ej5
set VARIANT $::env(VARIANT)
set ENABLE_CLOCK_GATING true
set TOP $::env(TOP)
set LIB_BASE $::env(LIB_BASE)
set PROJ_ROOT [file normalize [file dirname [info script]]/../..]

###############################################################################
# Directorio de salida
###############################################################################
set OUT_DIR $PROJ_ROOT/syn/outputs/$VARIANT
file mkdir $OUT_DIR
cd $OUT_DIR

###############################################################################
# Referencias fisicas (.ndm frame_timing) -- TODOS los flavors, base + cg
###############################################################################
set NDM_HVT      ${LIB_BASE}/ndm/saed14hvt_base_frame_timing.ndm
set NDM_RVT      ${LIB_BASE}/ndm/saed14rvt_base_frame_timing.ndm
set NDM_LVT      ${LIB_BASE}/ndm/saed14lvt_base_frame_timing.ndm
set NDM_SLVT     ${LIB_BASE}/ndm/saed14slvt_base_frame_timing.ndm
set NDM_HVT_CG   ${LIB_BASE}/ndm/saed14hvt_cg_frame_timing.ndm
set NDM_RVT_CG   ${LIB_BASE}/ndm/saed14rvt_cg_frame_timing.ndm
set NDM_LVT_CG   ${LIB_BASE}/ndm/saed14lvt_cg_frame_timing.ndm
set NDM_SLVT_CG  ${LIB_BASE}/ndm/saed14slvt_cg_frame_timing.ndm

set REF_NDMS [list \
    $NDM_HVT  $NDM_RVT  $NDM_LVT  $NDM_SLVT \
    $NDM_HVT_CG $NDM_RVT_CG $NDM_LVT_CG $NDM_SLVT_CG ]

###############################################################################
# Librerias de timing (.db)
#   target/link = corner SLOW (ss, 0.72V, 125C): peor caso setup.
#   Incluimos los 4 flavors base + cg.
###############################################################################
set DB ${LIB_BASE}/db
set SLOW_DBS [list \
    ${DB}/saed14hvt_base_ss0p72v125c.db  \
    ${DB}/saed14rvt_base_ss0p72v125c.db  \
    ${DB}/saed14lvt_base_ss0p72v125c.db  \
    ${DB}/saed14slvt_base_ss0p72v125c.db \
    ${DB}/saed14hvt_cg_ss0p72v125c.db    \
    ${DB}/saed14rvt_cg_ss0p72v125c.db    \
    ${DB}/saed14lvt_cg_ss0p72v125c.db    \
    ${DB}/saed14slvt_cg_ss0p72v125c.db   ]

set link_library   [concat "*" $SLOW_DBS]
set target_library $SLOW_DBS


# La lib de trabajo se borra siempre, asi el script es re-ejecutable
if {[get_libs -quiet ${TOP}.nlib] ne ""} { close_lib ${TOP}.nlib }
if {[file exists ${TOP}.nlib]} { file delete -force ${TOP}.nlib }

###############################################################################
# Crear la .nlib de trabajo con el tech file de SAED14
###############################################################################
create_lib ${TOP}.nlib \
    -technology ${LIB_BASE}/physical/saed14nm_1p9m_mw.tf \
    -ref_libs $REF_NDMS

###############################################################################
# Leer RTL
###############################################################################
set RTL_FILES [list \
    ${PROJ_ROOT}/rtl/${VARIANT}/${TOP}/fir/fir_pkg.sv \
    ${PROJ_ROOT}/rtl/${VARIANT}/${TOP}/${TOP}_pkg.sv \
    ${PROJ_ROOT}/rtl/${VARIANT}/${TOP}/fir/sat_trunc.sv \
    ${PROJ_ROOT}/rtl/${VARIANT}/${TOP}/fir/fir.sv \
    ${PROJ_ROOT}/rtl/${VARIANT}/${TOP}/${TOP}.sv \
    ${PROJ_ROOT}/rtl/${VARIANT}/${TOP}/${TOP}_top.sv
]

analyze -format sverilog $RTL_FILES
elaborate ${TOP}_top
set_top_module ${TOP}_top

###############################################################################
# Parasitics (tluplus) -- Cmax para el corner slow
###############################################################################
read_parasitic_tech -tlup ${LIB_BASE}/physical/saed14nm_1p9m_Cmax.tlup \
    -layermap ${LIB_BASE}/physical/saed14nm_tf_itf_tluplus.map -name Cmax

###############################################################################
# Unico escenario de sintesis: slow (ss + Cmax), con setup y hold habilitados
###############################################################################
create_corner slow
set_parasitic_parameters -late_spec Cmax -early_spec Cmax -corner slow

# Condiciones verificadas con report_lib saed14rvt_base_frame_timing.
# El nombre del PVT no es el nombre de una libreria separada.
current_corner slow
set_operating_conditions -library saed14rvt_base_frame_timing ss0p72v125c

create_mode functional

create_scenario -name func_slow -mode functional -corner slow
current_scenario func_slow
source ${PROJ_ROOT}/syn/inputs/fir.sdc

set_scenario_status func_slow -active true -setup true -hold true -leakage_power true -dynamic_power true

# Baseline: excluir explicitamente la insercion automatica de clock gates.
# Para el Ejercicio 5 cambiar ENABLE_CLOCK_GATING a true; no hay -gate_clock.
if {$ENABLE_CLOCK_GATING} {
    set_clock_gating_objects -include [get_modules ${TOP}_top]
    #set_propagated_clock [all_clocks]
} else {
    set_clock_gating_objects -exclude [get_modules ${TOP}_top]
}


# Reportes separados por ejercicio, arquitectura, periodo y variante.
set REPORT_DIR $PROJ_ROOT/reports/$EXERCISE/$TOP/${VARIANT}_T${PERIOD}_cg${ENABLE_CLOCK_GATING}
file mkdir $REPORT_DIR

###############################################################################
# Sintesis
###############################################################################
compile_fusion

###############################################################################
# Reportes y salidas
###############################################################################
# Hacer explicito el escenario y el tipo de analisis de cada reporte.
current_scenario func_slow
report_units > $OUT_DIR/units.rpt
report_scenarios > $OUT_DIR/scenarios.rpt
report_timing -delay_type max -max_paths 20 -significant_digits 6 > $OUT_DIR/timing.rpt
report_timing -delay_type min -max_paths 20 -significant_digits 6 > $OUT_DIR/timing_hold.rpt
report_area > $OUT_DIR/area.rpt
report_power > $OUT_DIR/power.rpt
report_qor -significant_digits 6 > $OUT_DIR/qor.rpt
report_clock_gating > $OUT_DIR/cg.rpt
report_threshold_voltage_groups > $OUT_DIR/vt_groups.rpt
report_pvt > $OUT_DIR/pvt_slow.rpt

# El SDF y el SDC exportados corresponden al unico escenario slow usado para GLS.
write_sdf $OUT_DIR/${TOP}.sdf
write_verilog $OUT_DIR/${TOP}_netlist.v
write_sdc -output $OUT_DIR/${TOP}.sdc
save_lib

# Guardar las condiciones de cada corrida junto con los reportes.
set run_file [open $OUT_DIR/run_conditions.rpt w]
puts $run_file "TOP=$TOP"
puts $run_file "VARIANT=$VARIANT"
puts $run_file "PERIOD=$PERIOD (ver unidades en units.rpt)"
puts $run_file "ENABLE_CLOCK_GATING=$ENABLE_CLOCK_GATING"
puts $run_file "Setup y hold: ss0p72v125c + Cmax (func_slow)."
close $run_file

foreach report_name {
    units scenarios timing timing_hold area power qor cg vt_groups
    pvt_slow run_conditions
} {
    file copy -force $OUT_DIR/${report_name}.rpt $REPORT_DIR
}

echo "=== Synthesis SAED14 complete ==="
echo "=== Outputs en: $OUT_DIR ==="
echo "=== Reportes de esta corrida en: $REPORT_DIR ==="
