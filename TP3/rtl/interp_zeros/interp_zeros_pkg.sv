package interp_zeros_pkg;
    import fir_pkg::*;

    localparam L = 4;   // Upsample
    localparam M = 3;   // Downsample

    localparam PAR_IN  = 90;
    localparam PAR_OUT = PAR_IN*L/M;

    typedef data_t [PAR_IN  - 1 : 0] par_din_t;
    typedef data_t [PAR_OUT - 1 : 0] par_dout_t;

    typedef data_t [N_TAPS   - 2 : 0] mem_t;
    typedef data_t [PAR_IN*L - 1 : 0] interp_din_t;
    typedef data_t [PAR_IN*L + N_TAPS - 2 : 0] regresor_t;

    // h[k] cuantizado en signed Q1.11
    localparam coeff_bus_t COEFFS = '{
         0: 12'hFFD,
         1: 12'hFF9,
         2: 12'hFF9,
         3: 12'hFFC,
         4: 12'h004,
         5: 12'h00C,
         6: 12'h00F,
         7: 12'h008,
         8: 12'hFF7,
         9: 12'hFE5,
        10: 12'hFDF,
        11: 12'hFF0,
        12: 12'h013,
        13: 12'h036,
        14: 12'h03F,
        15: 12'h01F,
        16: 12'hFDC,
        17: 12'hF9D,
        18: 12'hF8D,
        19: 12'hFC9,
        20: 12'h03F,
        21: 12'h0B1,
        22: 12'h0CD,
        23: 12'h063,
        24: 12'hF8B,
        25: 12'hEAF,
        26: 12'hE67,
        27: 12'hF2C,
        28: 12'h116,
        29: 12'h3B8,
        30: 12'h641,
        31: 12'h7CE,
        32: 12'h7CE,
        33: 12'h641,
        34: 12'h3B8,
        35: 12'h116,
        36: 12'hF2C,
        37: 12'hE67,
        38: 12'hEAF,
        39: 12'hF8B,
        40: 12'h063,
        41: 12'h0CD,
        42: 12'h0B1,
        43: 12'h03F,
        44: 12'hFC9,
        45: 12'hF8D,
        46: 12'hF9D,
        47: 12'hFDC,
        48: 12'h01F,
        49: 12'h03F,
        50: 12'h036,
        51: 12'h013,
        52: 12'hFF0,
        53: 12'hFDF,
        54: 12'hFE5,
        55: 12'hFF7,
        56: 12'h008,
        57: 12'h00F,
        58: 12'h00C,
        59: 12'h004,
        60: 12'hFFC,
        61: 12'hFF9,
        62: 12'hFF9,
        63: 12'hFFD
    };

endpackage : interp_zeros_pkg
