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

    par_din_t  data_gated; // Bus de entrada aislado: cero en los ciclos sin bloque valido

    //! Data gating por forzado a cero (Listado 1): si i_en = 0 los operandos
    //! quedan quietos en cero y la logica que sigue no conmuta con la basura del bus.
    generate
        for(genvar ix=0; ix<PAR_IN; ix++) begin : GATE
            assign data_gated[ix] = i_en ? i_data[ix] : '0;
        end
    endgenerate

    //! Entrada: carga todos los ciclos el bus ya aislado.
    always_ff @(posedge i_clk) begin
        in_r <= data_gated;
    end

    //! Historia y control. La historia solo avanza con bloques validos.
    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            hist_r   <= '0;
            valid_r  <= 1'b0;
            valid_rr <= 1'b0;
            o_valid  <= 1'b0;
        end else begin
            if(valid_r) begin
                hist_r <= in_r[PAR_IN-1 -: (N_TAPS-1)];
            end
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
                .i_data(regresor[start_idx +: N_TAPS]),
                .i_coeffs(COEFFS_PHASE[phase_idx]),
                .o_data(o_data[ix])
            );
        end
    endgenerate

endmodule
