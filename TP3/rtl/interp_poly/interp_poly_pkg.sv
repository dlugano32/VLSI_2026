package interp_poly_pkg;
    import fir_pkg::*;

    localparam L = 4;   // Upsample
    localparam M = 3;   // Downsample

    localparam PAR_IN  = 90;
    localparam PAR_OUT = PAR_IN*L/M;

    localparam N_PHASES = L;

    typedef data_t      [PAR_IN          - 1 : 0] par_din_t;
    typedef data_t      [PAR_OUT         - 1 : 0] par_dout_t;
    typedef coeff_bus_t [N_PHASES        - 1 : 0] coeff_phases_t;
    typedef data_t      [N_TAPS          - 2 : 0] mem_t;
    typedef data_t      [PAR_IN + N_TAPS - 2 : 0] regresor_t;

    // E_p[r] = h[r*L+p]. Cuatro fases de 16 taps, signed Q1.11.
    // Tap 0 corresponde a la muestra mas reciente de la ventana del FIR.
    localparam coeff_phases_t COEFFS_PHASE = '{
        0: '{
             0: 12'hFFD,
             1: 12'h004,
             2: 12'hFF7,
             3: 12'h013,
             4: 12'hFDC,
             5: 12'h03F,
             6: 12'hF8B,
             7: 12'h116,
             8: 12'h7CE,
             9: 12'hF2C,
            10: 12'h063,
            11: 12'hFC9,
            12: 12'h01F,
            13: 12'hFF0,
            14: 12'h008,
            15: 12'hFFC
        },
        1: '{
             0: 12'hFF9,
             1: 12'h00C,
             2: 12'hFE5,
             3: 12'h036,
             4: 12'hF9D,
             5: 12'h0B1,
             6: 12'hEAF,
             7: 12'h3B8,
             8: 12'h641,
             9: 12'hE67,
            10: 12'h0CD,
            11: 12'hF8D,
            12: 12'h03F,
            13: 12'hFDF,
            14: 12'h00F,
            15: 12'hFF9
        },
        2: '{
             0: 12'hFF9,
             1: 12'h00F,
             2: 12'hFDF,
             3: 12'h03F,
             4: 12'hF8D,
             5: 12'h0CD,
             6: 12'hE67,
             7: 12'h641,
             8: 12'h3B8,
             9: 12'hEAF,
            10: 12'h0B1,
            11: 12'hF9D,
            12: 12'h036,
            13: 12'hFE5,
            14: 12'h00C,
            15: 12'hFF9
        },
        3: '{
             0: 12'hFFC,
             1: 12'h008,
             2: 12'hFF0,
             3: 12'h01F,
             4: 12'hFC9,
             5: 12'h063,
             6: 12'hF2C,
             7: 12'h7CE,
             8: 12'h116,
             9: 12'hF8B,
            10: 12'h03F,
            11: 12'hFDC,
            12: 12'h013,
            13: 12'hFF7,
            14: 12'h004,
            15: 12'hFFD
        }
    };

endpackage : interp_poly_pkg
