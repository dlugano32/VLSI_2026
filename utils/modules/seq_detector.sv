// 4  bits de inicio de secuencia que son 1101
// 10 bits de información
// 1,2,3,...,14

module seq_detector #(
    parameter COUNT = 10,
) (
    input  logic i_clk,
    input  logic i_rst,
    input  logic i_en,
    input  logic i_data,
    output logic o_valid
    output logic o_data
);

    localparam CNT_W = $clog2(COUNT)
    localparam N_STATE = 5;
    localparam B_STATE = $clog(N_STATE);

    typedef logic [B_STATE - 1 : 0] state_t;
    typedef enum state_t {IDLE, BIT_1, BIT_2, BIT_3, RUNNING} state_e;
    
    state_e state_r;
    state_e state_next;

    logic [CNT_W - 1 : 0] count_r;

    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            state_r <= IDLE;
        end else if (i_en) begin
            state_r <= state_next;
        end
    end

    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            count_r <= 'd0;
        end else if(state_r == RUNNING) begin
            count_r <= count_r + 'd1;
        end else begin
            count_r <= 'd0;
        end
    end

    always_ff @(posedge i_clk) begin
        if(i_rst) begin
            o_data  <= '0;
            o_valid <= '0;
        end else begin
            if(state_r == RUNNING) begin
                o_data[count_r] <= i_data;
            end
            o_valid <= cnt_done;
        end
    end

    assign cnt_done = (count_r == 'd9); 

    always_comb begin
        state_next = IDLE;
        case(state_r)
            IDLE: begin
                if(i_data)
                    state_next = BIT_1;
            end

            BIT_1: begin
                if(i_data)
                    state_next = BIT_2;
            end

            BIT_2: begin
                if(i_data)
                    state_next = BIT_2;
                else
                    state_next = BIT_3;
            end
            
            BIT_3: begin
                if(i_data)
                    state_next = RUNNING;
            end

            RUNNING: begin
                if(!cnt_done) begin
                    state_next = RUNNING;
                end
            end
        endcase
    end

endmodule
