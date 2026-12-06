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

    output logic      o_valid,
    output par_dout_t o_data
);

    par_din_t    in_r;        // Registro de entrada: bloque actual
    data_t       fill_r;      // Registro del valor de relleno
    mem_t        hist_r;      // Registro de historia: ultimas N-1 muestras de tasa alta
    interp_din_t interp_data; // Bloque actual a tasa alta, con relleno
    regresor_t   regresor;    // Ventana = {bloque a tasa alta, historia}

    logic valid_r;            // in_r tiene un bloque valido
    logic valid_rr;           // pp_r tiene productos de un bloque valido

    par_din_t    data_gated;  // Bus de entrada aislado: cero en los ciclos sin bloque valido

    //! Data gating por forzado a cero: si i_en = 0 los operandos
    //! quedan quietos en cero y la logica que sigue no conmuta con la basura del bus.
    generate
        for(genvar ix=0; ix<PAR_IN; ix++) begin : GATE
            assign data_gated[ix] = i_en ? i_data[ix] : '0;
        end
    endgenerate

    //! Entrada: carga todos los ciclos el bus ya aislado.
    always_ff @(posedge i_clk) begin
        in_r   <= data_gated;
        fill_r <= i_fill;
    end

    //! Insercion de relleno: posiciones fijas del vector de tasa alta.
    generate
        for(genvar ix=0; ix<PAR_IN*L; ix++) begin
            if(ix % L == 0)
                assign interp_data[ix] = in_r[ix/L];
            else
                assign interp_data[ix] = fill_r;
        end
    endgenerate

    //! Historia y control. La historia solo avanza con bloques validos.
    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            hist_r   <= '0;
            valid_r  <= 1'b0;
            valid_rr <= 1'b0;
            o_valid  <= 1'b0;
        end else begin
            if(valid_r) begin
                hist_r <= interp_data[PAR_IN*L-1 -: (N_TAPS-1)];
            end
            valid_r  <= i_en;     // Etapa de entrada
            valid_rr <= valid_r;  // Etapa de productos
            o_valid  <= valid_rr; // Etapa de salida
        end
    end

    assign regresor = {interp_data, hist_r};

    generate
        for (genvar ix = 0; ix < PAR_OUT; ix++) begin : FILTERS
            localparam start_idx = ix * M;

            fir u_fir (
                .i_clk(i_clk),
                .i_data(regresor[start_idx +: N_TAPS]),
                .i_coeffs(COEFFS),
                .o_data(o_data[ix])
            );
        end
    endgenerate

endmodule
