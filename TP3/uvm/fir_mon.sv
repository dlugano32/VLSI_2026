class fir_mon;

    virtual fir_if.MON vif;
    mailbox #(data_t) mon2scb;

    function new(virtual fir_if.MON vif, mailbox #(data_t) mon2scb);
        this.vif = vif;
        this.mon2scb = mon2scb;
    endfunction

    task run();
        data_t sample;

        forever begin
            @(vif.cb_mon);

            if (!vif.cb_mon.i_rst && (vif.cb_mon.o_valid === 1'b1)) begin
                // Indice 0 es la muestra mas antigua del bloque de salida.
                for (int ix = 0; ix < PAR_OUT; ix++) begin
                    sample = vif.cb_mon.o_data[ix];
                    mon2scb.put(sample);
                end
            end
        end
    endtask

endclass
