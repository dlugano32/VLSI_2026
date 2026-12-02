`timescale 1ps/1ps

module fir
    import fir_pkg::*;
(
    input  logic       i_clk,
    input  logic       i_rst,
    input  logic       i_en,
    input  data_bus_t  i_data,
    input  coeff_bus_t i_coeffs,

    output data_t      o_data
);

    logic valid_r;

    prod_bus_t pp;
    prod_bus_t pp_r;

    //! La ventana llega en orden temporal: i_data[0] es la mas antigua.
    //! El tap ix usa x[n-ix]: i_coeffs[0] multiplica la mas reciente.
    generate
        for(genvar ix = 0; ix < N_TAPS; ix++) begin
            assign pp[ix] = i_data[N_TAPS-1-ix] * i_coeffs[ix];
        end
    endgenerate


    //! Primera etapa: registrar los productos de la ventana valida.
    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            pp_r    <= '0;
            valid_r <= 1'b0;
        end else begin
            valid_r <= i_en;
            if(i_en) begin
                pp_r <= pp;
            end
        end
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

    //! Segunda etapa: registrar la salida cuando los productos son validos.
    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            o_data <= '0;
        end else if(valid_r) begin
            o_data <= data_out;
        end
    end

endmodule
