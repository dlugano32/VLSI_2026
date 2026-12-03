`timescale 1ps/1ps

// Ejercicio 2e: reloj corriendo sin datos validos y con la entrada quieta.

module fir_tb;

    localparam time CLK_PERIOD  = 1.5ns;
    localparam int  RST_CYCLES  = 5;
    localparam int  IDLE_CYCLES = 1000;

    logic           clk = 1'b0;
    logic           rst;
    logic           valid;
    logic [11  : 0] fill;
    logic [359 : 0] data;
    logic           o_valid;
    logic [479 : 0] o_data;

    always #(CLK_PERIOD/2) clk = ~clk;

    interp_zeros_top u_interp_zeros (
        .i_clk   (clk),
        .i_rst   (rst),
        .i_en    (valid),
        .i_fill  (fill),
        .i_data  (data),
        .o_valid (o_valid),
        .o_data  (o_data)
    );

    /*
    interp_poly_top u_interp_poly (
        .i_clk   (clk),
        .i_rst   (rst),
        .i_en    (valid),
        .i_fill  (fill),
        .i_data  (data),
        .o_valid (o_valid),
        .o_data  (o_data)
    );
    */

    // Solo en el testbench de GLS: anotar los retardos del SDF
    initial $sdf_annotate("syn/outputs/interp_zeros.sdf", u_interp_zeros, , , "MAXIMUM");

    initial begin
        // Entrada quieta y sin bloques validos durante toda la simulacion
        valid = 1'b0;
        fill  = '0;
        data  = '0;

        rst = 1'b1;
        repeat (RST_CYCLES) @(negedge clk);
        rst = 1'b0;

        //! El dump arranca despues del reset: el SAIF mide solo el regimen sin datos
        $fsdbDumpfile("gls/waves/interp_zeros_idle.fsdb");
        $fsdbDumpvars(0, fir_tb);

        repeat (IDLE_CYCLES) @(posedge clk);

        if (o_valid !== 1'b0)
            $fatal(1, "o_valid se activo sin bloques validos a la entrada");

        $display("=== Idle simulation finished: %0d cycles ===", IDLE_CYCLES);
        $finish;
    end
endmodule
