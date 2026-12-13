`timescale 1ps/1ps

module interp_zeros_top
    import interp_zeros_pkg ::*;
    import fir_pkg::*;
(
    input  logic         i_clk,
    input  logic         i_rst,
    input  logic         i_en,
    input  data_t        i_fill,
    input  logic [359:0] i_data,    // PAR_IN  (30) x NB_DATA (12)

    output logic         o_valid,
    output logic [479:0] o_data     // PAR_OUT (40) x NB_DATA (12)
);

    interp_zeros u_core (
        .i_clk   (i_clk),
        .i_rst   (i_rst),
        .i_en    (i_en),
        .i_fill  (i_fill),
        .i_data  (i_data),
        .o_valid (o_valid),
        .o_data  (o_data)
    );

endmodule
