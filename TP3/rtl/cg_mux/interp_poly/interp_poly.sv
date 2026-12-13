`timescale 1ps/1ps

module interp_poly
    import interp_poly_pkg ::*;
    import fir_pkg::*;
(
    input  logic      i_clk,
    input  logic      i_rst,
    input  logic      i_en,
    input  data_t     i_fill,
    input  par_din_t  i_data,

    output logic      o_valid,
    output par_dout_t o_data
);

    par_din_t  in_r;      // Registro de entrada: bloque actual
    mem_t      hist_r;    // Registro de historia: cola del ultimo bloque valido
    regresor_t regresor;  // Ventana = {bloque actual, historia}

    logic valid_r;        // in_r tiene un bloque valido
    logic valid_rr;       // pp_r tiene productos de un bloque valido

    //! Entrada (Ej. 5a): enable escrito a mano como multiplexor de
    //! realimentacion explicito. Sin i_en el registro recarga su propio valor.
    par_din_t in_d;
    assign in_d = i_en ? i_data : in_r;

    always_ff @(posedge i_clk) begin
        in_r <= in_d;
    end

    //! Historia (Ej. 5a): solo avanza con bloques validos, con el enable
    //! escrito como multiplexor de realimentacion explicito.
    mem_t hist_d;
    assign hist_d = valid_r ? in_r[PAR_IN-1 -: (N_TAPS-1)] : hist_r;

    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            hist_r <= '0;
        end else begin
            hist_r <= hist_d;
        end
    end

    //! Control
    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            valid_r  <= 1'b0;
            valid_rr <= 1'b0;
            o_valid  <= 1'b0;
        end else begin
            valid_r  <= i_en;     // Etapa de entrada
            valid_rr <= valid_r;  // Etapa de productos
            o_valid  <= valid_rr; // Etapa de salida
        end
    end

    assign regresor = {in_r, hist_r};

    generate
        for (genvar ix = 0; ix < PAR_OUT; ix++) begin : FILTERS
            localparam start_idx = (ix * M) / L;
            localparam phase_idx = (ix * M) % L;

            fir u_fir (
                .i_clk(i_clk),
                .i_en(valid_rr),
                .i_data(regresor[start_idx +: N_TAPS]),
                .i_coeffs(COEFFS_PHASE[phase_idx]),
                .o_data(o_data[ix])
            );
        end
    endgenerate

endmodule
