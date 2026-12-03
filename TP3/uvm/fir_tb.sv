`timescale 1ps/1ps

module fir_tb;
    import fir_tb_pkg::*;

    localparam time CLK_PERIOD = 1500ps;
    logic clk = 1'b0;
    always #(CLK_PERIOD/2) clk = ~clk;

    fir_if vif(clk);

    /*
    interp_zeros_top u_interp_zeros (
        .i_clk   (clk),
        .i_rst   (vif.i_rst),
        .i_en    (vif.i_valid),
        .i_fill  (vif.i_fill),
        .i_data  (vif.i_data),
        .o_valid (vif.o_valid),
        .o_data  (vif.o_data)
    );
    */
    
    interp_poly_top u_interp_poly (
        .i_clk   (clk),
        .i_rst   (vif.i_rst),
        .i_en    (vif.i_valid),
        .i_fill  (vif.i_fill),
        .i_data  (vif.i_data),
        .o_valid (vif.o_valid),
        .o_data  (vif.o_data)
    );
    
    fir_program u_tb (.vif(vif), .clk(clk));

    //! El fsdb genera las waves de GLS con los SDF
    initial begin
       $fsdbDumpfile("gls/waves/interp_poly_gls.fsdb");
       $fsdbDumpvars(0, fir_tb);
    end

    // Solo en el testbench de GLS: anotar los retardos del SDF
    // initial $sdf_annotate("syn/outputs/interp_poly.sdf", u_interp_poly, , , "MAXIMUM");

    //! Waveform generation
    initial begin
        $dumpfile("sim/waves/interp_poly.vcd");
        $dumpvars(0, fir_tb);
    end

    // Un archivo faltante o una salida que nunca llega no debe colgar simv.
    initial begin
        repeat (4*N_BLOCKS + 30) @(posedge clk);
        $fatal(1, "Timeout: no se completaron las %0d muestras esperadas", N_EXPECTED);
    end
endmodule

program automatic fir_program(fir_if vif, input logic clk);
    import fir_tb_pkg::*;
    fir_env env;

    initial begin
        $display("=== Simulation started ===");
        env = new(vif);
        env.run();
        $display("=== Simulation Finished ===");
        $finish;
    end
endprogram
