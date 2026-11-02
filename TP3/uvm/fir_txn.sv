class fir_txn;
    typedef enum { SEND_BLOCK, IDLE, STOP } op_t;

    rand op_t      op;
    rand par_din_t data = '0;
endclass
