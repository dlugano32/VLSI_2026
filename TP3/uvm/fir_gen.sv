class fir_gen;

    mailbox #(fir_txn) gen2drv;
    string stimulus_file;
    string valid_file;
    bit gapped;
    bit fill_gaps;   // los huecos se rellenan en el TB (OCC)
    int occ;         // ocupacion [%]

    function new(mailbox #(fir_txn) gen2drv);
        this.gen2drv = gen2drv;
        //! OCC=100/75/50/25 (Ej. 5e): mismos datos que el estimulo estandar y solo
        //! cambia el patron de valid. GAPPED: estimulo con huecos original (d = 0.5).
`ifdef OCC
        gapped        = 1'b1;
        fill_gaps     = 1'b1;
        occ           = `OCC;
        stimulus_file = "uvm/vectors/stimulus_q1_11.hex";
        valid_file    = $sformatf("uvm/vectors/stimulus_occ%0d_valid.txt", occ);
`elsif GAPPED
        gapped        = 1'b1;
        fill_gaps     = 1'b0;
        occ           = 50;
        stimulus_file = "uvm/vectors/stimulus_gapped_q1_11.hex";
        valid_file    = "uvm/vectors/stimulus_gapped_valid.txt";
`else
        gapped        = 1'b0;
        fill_gaps     = 1'b0;
        occ           = 100;
        stimulus_file = "uvm/vectors/stimulus_q1_11.hex";
        valid_file    = "";
`endif
    endfunction

    task run();
        data_t  samples [0:2*N_INPUTS-1];
        logic   enables [0:4*N_BLOCKS-1];
        int     cycles;
        int     n_samples;
        int     next_sample;
        int     valid_blocks;
        int     gap_seed;
        fir_txn txn;

        cycles = gapped ? N_BLOCKS*100/occ : N_BLOCKS;
        if (N_BLOCKS*100 % occ != 0)
            $fatal(1, "Ocupacion %0d%% no da un numero entero de ciclos", occ);
        // Con OCC el archivo solo tiene los bloques validos; con GAPPED, uno por ciclo.
        n_samples    = fill_gaps ? N_INPUTS : cycles*PAR_IN;
        next_sample  = 0;
        valid_blocks = 0;
        gap_seed     = 43;  // basura de los huecos: igual en todas las corridas
        foreach (samples[ix]) samples[ix] = 'x;
        foreach (enables[ix]) enables[ix] = 'x;

        $display("Stimulus file: %s", stimulus_file);
        $readmemh(stimulus_file, samples, 0, n_samples-1);
        if (gapped) begin
            $display("Valid file: %s (ocupacion %0d%%, %0d ciclos)", valid_file, occ, cycles);
            $readmemb(valid_file, enables, 0, cycles-1);
        end else begin
            for (int cycle = 0; cycle < cycles; cycle++) enables[cycle] = 1'b1;
        end

        for (int cycle = 0; cycle < cycles; cycle++) begin
            if ($isunknown(enables[cycle]))
                $fatal(1, "Valid del ciclo %0d no cargado desde %s", cycle, valid_file);

            txn = new();
            txn.op = enables[cycle] ? fir_txn::SEND_BLOCK : fir_txn::IDLE;

            for (int ix = 0; ix < PAR_IN; ix++) begin
                if (fill_gaps && !enables[cycle]) begin
                    txn.data[ix] = $random(gap_seed);
                end else begin
                    if ($isunknown(samples[next_sample]))
                        $fatal(1, "Muestra %0d no cargada desde %s", next_sample, stimulus_file);
                    txn.data[ix] = samples[next_sample];
                    next_sample++;
                end
            end

            gen2drv.put(txn);
            if (enables[cycle]) valid_blocks++;
        end
        if (valid_blocks != N_BLOCKS)
            $fatal(1, "Se esperaban %0d bloques validos, se cargaron %0d", N_BLOCKS, valid_blocks);

        // Solo drenar el pipeline: no enviar bloques validos extra ni cola de FIR.
        repeat (DRAIN_CYCLES) begin
            txn = new();
            txn.op = fir_txn::IDLE;
            gen2drv.put(txn);
        end
        txn = new();
        txn.op = fir_txn::STOP;
        gen2drv.put(txn);
    endtask
endclass
