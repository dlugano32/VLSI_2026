`timescale 1ps/1ps

module fir_tb;
    import fir_tb_pkg::*;

    localparam time CLK_PERIOD = 1500ps;
    logic clk = 1'b0;
    always #(CLK_PERIOD/2) clk = ~clk;

    fir_if vif(clk);

    //! Arquitectura bajo prueba: el Makefile define TOP_POLY si TOP=interp_poly.
    //! El nombre de instancia u_<top> es el que usa power.tcl (-strip_path).
`ifdef TOP_POLY
    interp_poly_top u_interp_poly (
`else
    interp_zeros_top u_interp_zeros (
`endif
        .i_clk   (clk),
        .i_rst   (vif.i_rst),
        .i_en    (vif.i_valid),
        .i_fill  (vif.i_fill),
        .i_data  (vif.i_data),
        .o_valid (vif.o_valid),
        .o_data  (vif.o_data)
    );

    fir_program u_tb (.vif(vif), .clk(clk));

    //! Ondas: el Makefile define FSDB_FILE segun TOP, VARIANT y tipo de corrida.
`ifdef FSDB_FILE
    initial begin
        $fsdbDumpfile(`FSDB_FILE);
        $fsdbDumpvars(0, fir_tb);
    end
`endif

    //! SDF: solo en la GLS con retardos (no en RTL ni en gls-func).
`ifdef SDF_FILE
`ifdef TOP_POLY
    initial $sdf_annotate(`SDF_FILE, u_interp_poly, , , "MAXIMUM");
`else
    initial $sdf_annotate(`SDF_FILE, u_interp_zeros, , , "MAXIMUM");
`endif
`endif

    // Un archivo faltante o una salida que nunca llega no debe colgar simv.
    initial begin
        repeat (5*N_BLOCKS + 30) @(posedge clk);  // alcanza para OCC=25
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
