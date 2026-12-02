`timescale 1ps/1ps

module interp_zeros
    import interp_zeros_pkg ::*;
    import fir_pkg::*;
(
    input  logic     i_clk,
    input  logic     i_rst,
    input  logic     i_en,
    input  data_t    i_fill,
    input  par_din_t i_data,

    output logic     o_valid,
    output par_dout_t o_data
);

    mem_t mem_r;
    interp_din_t interp_data;
    logic input_valid_r;
    logic valid_r;

    regresor_t regresor_r;

    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            mem_r         <= '0;
            regresor_r    <= '0;

            input_valid_r <= 1'b0;
            valid_r       <= 1'b0;
            o_valid       <= 1'b0;
        end else begin
            if(i_en) begin
                mem_r <= interp_data[PAR_IN*L-1 -: (N_TAPS-1)];
                regresor_r <= {interp_data, mem_r};
            end
            input_valid_r <= i_en;    // Etapa de entrada data
            valid_r <= input_valid_r; // Etapa de producto
            o_valid <= valid_r;       // Etapa de arbol de suma
        end
    end

    generate
        for(genvar ix=0; ix<PAR_IN*L; ix++) begin
            if(ix % L == 0)
                assign interp_data[ix] = i_data[ix/L];
            else
                assign interp_data[ix] = i_fill;
        end
    endgenerate

    generate
        for (genvar ix = 0; ix < PAR_OUT; ix++) begin : FILTERS
            localparam start_idx = ix * M;

            fir u_fir (
                .i_clk(i_clk),
                .i_rst(i_rst),
                .i_en(input_valid_r),
                .i_data(regresor_r[start_idx +: N_TAPS]),
                .i_coeffs(COEFFS),
                .o_data(o_data[ix])
            );
        end
    endgenerate

endmodule
