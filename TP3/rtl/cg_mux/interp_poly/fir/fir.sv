`timescale 1ps/1ps

module fir
    import fir_pkg::*;
(
    input  logic       i_clk,
    input  logic       i_en,      // Habilita el registro de salida (bloque valido)
    input  data_bus_t  i_data,
    input  coeff_bus_t i_coeffs,

    output data_t      o_data
);

    prod_bus_t pp;
    prod_bus_t pp_r;

    //! La ventana llega en orden temporal: i_data[0] es la mas antigua.
    //! El tap ix usa x[n-ix]: i_coeffs[0] multiplica la mas reciente.
    generate
        for(genvar ix = 0; ix < N_TAPS; ix++) begin
            assign pp[ix] = i_data[N_TAPS-1-ix] * i_coeffs[ix];
        end
    endgenerate

    //! Etapa de productos: pipeline puro, carga todos los ciclos (sin enable).
    always_ff @(posedge i_clk) begin
        pp_r <= pp;
    end

    out_fr_t sum;

    //! Sum tree
    always_comb begin
        sum = out_fr_t'(0);
        for(int ix = 0; ix < N_TAPS; ix++) begin
            sum = sum + out_fr_t'(pp_r[ix]);
        end
    end

    data_t data_out;

    //! Saturation and Truncation
    trunc_n_sat #(
        .NB_IN(NB_OUT_FR),
        .NBF_IN(NBF_OUT_FR),
        .NB_OUT(NB_DATA),
        .NBF_OUT(NBF_DATA)
    ) u_trunc_n_sat (
        .i_data(sum),
        .o_data(data_out)
    );

    //! Etapa de salida (Ej. 5a): enable escrito a mano como multiplexor de
    //! realimentacion explicito. Sin i_en el registro recarga su propio valor.
    data_t out_d;
    assign out_d = i_en ? data_out : o_data;

    always_ff @(posedge i_clk) begin
        o_data <= out_d;
    end

endmodule
