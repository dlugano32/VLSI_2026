set TOP $::env(TOP)
set VARIANT $::env(VARIANT)
set OCC_TAG [expr {[info exists ::env(OCC_TAG)] ? $::env(OCC_TAG) : ""}]
set LIB_BASE $::env(LIB_BASE)
set PROJ_ROOT [file normalize [file dirname [info script]]/../..]
set PWR_DIR ${PROJ_ROOT}/power/outputs/${TOP}/${VARIANT}${OCC_TAG}
set DB ${LIB_BASE}/db

set link_path [list * \
    ${DB}/saed14hvt_base_ss0p72v125c.db ${DB}/saed14rvt_base_ss0p72v125c.db \
    ${DB}/saed14lvt_base_ss0p72v125c.db ${DB}/saed14slvt_base_ss0p72v125c.db \
    ${DB}/saed14hvt_cg_ss0p72v125c.db ${DB}/saed14rvt_cg_ss0p72v125c.db \
    ${DB}/saed14lvt_cg_ss0p72v125c.db ${DB}/saed14slvt_cg_ss0p72v125c.db ]

set power_enable_analysis true
set power_analysis_mode averaged

read_verilog ${PROJ_ROOT}/syn/outputs/${VARIANT}/${TOP}_netlist.v
current_design ${TOP}_top
link_design
read_sdc ${PROJ_ROOT}/syn/outputs/${VARIANT}/${TOP}.sdc

read_saif ${PROJ_ROOT}/gls/waves/${TOP}_gls_${VARIANT}${OCC_TAG}.saif -strip_path fir_tb/u_${TOP}
    
update_power

file mkdir ${PWR_DIR}

report_power > ${PWR_DIR}/power.rpt
report_power -hierarchy > ${PWR_DIR}/power_hier.rpt
report_switching_activity -list_not_annotated > ${PWR_DIR}/activity.rpt