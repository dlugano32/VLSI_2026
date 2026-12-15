//! Paquete de la arquitectura bajo prueba. El Makefile lo define con
//! +define+TOP_PKG=<top>_pkg; por defecto, interp_zeros.
`ifndef TOP_PKG
`define TOP_PKG interp_zeros_pkg
`endif

package fir_tb_pkg;

    import fir_pkg::*;
    import `TOP_PKG::*;

    localparam int N_INPUTS      = 2070;
    localparam int N_EXPECTED    = N_INPUTS*L/M;
    localparam int N_BLOCKS      = N_INPUTS/PAR_IN;
    localparam int DRAIN_CYCLES  = 4;

    `include "fir_txn.sv"
    `include "fir_drv.sv"
    `include "fir_mon.sv"
    `include "fir_gen.sv"
    `include "fir_scb.sv"
    `include "fir_env.sv"

endpackage
