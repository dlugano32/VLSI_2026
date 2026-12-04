`timescale 1ps/1ps

module uart_rx (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,
    input  logic        i_data,
    input  logic        i_parity,
    input  logic        i_parity_pol,
    input  logic [15:0] i_limit,    
    output logic [7:0]  o_data
);

    logic [1:0] meta_r;
    logic data_sync;
    logic pulse;
    logic end_data;

    always_ff @(posedge i_clk) begin : SYNC
        meta_r[0] <= i_data;
        meta_r[1] <= meta_r[0];
    end

    assign data_sync = meta_r[1];

    localparam N_STATES = 5;

    localparam int IDLE = 0;
    localparam int CHECK_START = 1;
    localparam int DATA   = 2;
    localparam int PARITY = 3;
    localparam int STOP   = 4;

    typedef logic [N_STATES - 1 : 0] state_t;

    typedef enum state_t { 
        ST_IDLE         = 1 << IDLE,
        ST_CHECK_START  = 1 << CHECK_START,
        ST_DATA         = 1 << DATA,
        ST_PARITY       = 1 << PARITY,
        ST_STOP         = 1 << STOP

    } state_e;

    state_t state_r, state_next;

    always_ff @(posedge i_clk) begin : STATE_R
        if(!i_rst_n) begin
            state_r <= ST_IDLE;
        end else if (i_en) begin
            state_r <= state_next;
        end
    end

    always_comb begin : NEXT_STATE
        state_next = state_r;
        
        case(state_r)
            ST_IDLE: begin
                if(!data_sync) begin
                    state_next = ST_CHECK_START;
                end
            end

            ST_CHECK_START: begin
                if(pulse && !data_sync) begin
                    state_next = ST_DATA;
                end else begin
                    state_next = ST_IDLE;
                end
            end

            ST_DATA: begin
                if(end_data && !i_parity) begin
                    state_next = ST_STOP;
                end else begin
                    state_next = ST_PARITY;
                end
            end

            ST_PARITY: begin
                if(pulse) begin
                    state_next = ST_STOP;
                end
            end

            ST_STOP: begin
                if(pulse && data_sync) begin
                    state_next = ST_IDLE;
                end
            end
            
            default: state_next = state_r;
        endcase
    end

    logic [15 : 0] data_cnt_r, data_cnt_next, limit;

    always_ff @(posedge i_clk) begin : DATA_COUNTER
        if(!i_rst_n) begin
            data_cnt_r <= '0;
        end else if(i_en) begin
            if(pulse) begin
                data_cnt_r <= '0;
            end else begin
                data_cnt_r <= data_cnt_next;
            end
        end
    end

    assign data_cnt_next = (!state_r[IDLE]) ? data_cnt_r + 16'd1 : data_cnt_r;

    // Si estamos en check_start, el limite de contador es N/2, sino es N
    assign limit = state_r[CHECK_START] ? i_limit>>1 : i_limit;

    assign pulse = data_cnt_r == limit;


    logic [3 : 0] idx_cnt_r, next_idx_cnt;

    always_ff @(posedge i_clk) begin : IDX_COUNTER
        if(!i_rst_n) begin
            idx_cnt_r <= '0;
        end else if(i_en) begin
            idx_cnt_r <= next_idx_cnt;
        end
    end

    assign next_idx_cnt = (state_r[DATA] && pulse) ? (idx_cnt_r + 1) : idx_cnt_r;


    logic [7:0] data_r;

    always_ff @(posedge i_clk) begin : DATA_R
        if(!i_rst_n) begin
            data_r <= '0;
        end else if(i_en && pulse) begin
            data_r[idx_cnt_r] <=  data_sync;
        end
    end

    assign end_data = ((idx_cnt_r == 3'd7) && pulse);

    //! 8E1 bit de paridad indica par//even
    //! 8O1 bit de paridad indica impar//odd
    logic parity, parity_pol;

    assign parity = i_parity_pol ^ (^data_r);

    assign o_error = (state_r[STOP]   && pulse && !data_sync) |
                     (state_r[PARITY] && pulse && (parity != data_sync));
endmodule