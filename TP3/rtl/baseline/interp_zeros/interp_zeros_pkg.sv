package interp_zeros_pkg;
    import fir_pkg::*;

    localparam L = 4;   // Upsample
    localparam M = 3;   // Downsample

    localparam PAR_IN  = 30;
    localparam PAR_OUT = PAR_IN*L/M;

    typedef data_t [PAR_IN  - 1 : 0] par_din_t;
    typedef data_t [PAR_OUT - 1 : 0] par_dout_t;

    typedef data_t [N_TAPS   - 2 : 0] mem_t;
    typedef data_t [PAR_IN*L - 1 : 0] interp_din_t;
    typedef data_t [PAR_IN*L + N_TAPS - 2 : 0] regresor_t;

    // h[k] cuantizado en signed Q1.11
    localparam coeff_bus_t COEFFS = '{
         0: 12'hFFB,
         1: 12'hFF1,
         2: 12'hFEB,
         3: 12'hFF3,
         4: 12'h013,
         5: 12'h044,
         6: 12'h061,
         7: 12'h037,
         8: 12'hFB5,
         9: 12'hF0C,
        10: 12'hEBA,
        11: 12'hF49,
        12: 12'h0FE,
        13: 12'h38E,
        14: 12'h629,
        15: 12'h7CD,
        16: 12'h7CD,
        17: 12'h629,
        18: 12'h38E,
        19: 12'h0FE,
        20: 12'hF49,
        21: 12'hEBA,
        22: 12'hF0C,
        23: 12'hFB5,
        24: 12'h037,
        25: 12'h061,
        26: 12'h044,
        27: 12'h013,
        28: 12'hFF3,
        29: 12'hFEB,
        30: 12'hFF1,
        31: 12'hFFB
    };

endpackage : interp_zeros_pkg
