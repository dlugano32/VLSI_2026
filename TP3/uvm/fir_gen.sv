class fir_gen;

    mailbox #(fir_txn) gen2drv;
    string stimulus_file;
    string valid_file;
    bit gapped;

    function new(mailbox #(fir_txn) gen2drv);
        this.gen2drv = gen2drv;
        // Cambiar a 1 para usar los archivos con huecos de los ejercicios 4/5.
        gapped = 1'b0;

        if (gapped)
            stimulus_file = "model/vectors/stimulus_gapped_q1_11.hex";
        else
        stimulus_file = "model/vectors/stimulus_q1_11.hex";
        valid_file = "model/vectors/stimulus_gapped_valid.txt";
    endfunction

    task run();
        data_t  samples [0:2*N_INPUTS-1];
        logic   enables [0:2*N_BLOCKS-1];
        int     cycles;
        int     valid_blocks;
        fir_txn txn;

        cycles = gapped ? 2*N_BLOCKS : N_BLOCKS;
        valid_blocks = 0;
        foreach (samples[ix]) samples[ix] = 'x;
        foreach (enables[ix]) enables[ix] = 'x;

        $display("Stimulus file: %s", stimulus_file);
        $readmemh(stimulus_file, samples, 0, cycles*PAR_IN-1);
        if (gapped) begin
            $display("Valid file: %s", valid_file);
            $readmemb(valid_file, enables);
        end else begin
            for (int cycle = 0; cycle < cycles; cycle++) enables[cycle] = 1'b1;
        end

        for (int cycle = 0; cycle < cycles; cycle++) begin
            if ($isunknown(enables[cycle]))
                $fatal(1, "Valid del ciclo %0d no cargado desde %s", cycle, valid_file);

            txn = new();
            txn.op = enables[cycle] ? fir_txn::SEND_BLOCK : fir_txn::IDLE;

            for (int ix = 0; ix < PAR_IN; ix++) begin
                if ($isunknown(samples[cycle*PAR_IN+ix]))
                    $fatal(1, "Muestra %0d no cargada desde %s", cycle*PAR_IN+ix, stimulus_file);
                txn.data[ix] = samples[cycle*PAR_IN+ix];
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
