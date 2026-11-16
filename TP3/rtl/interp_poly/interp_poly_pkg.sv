package interp_poly_pkg;
    import fir_pkg::*;

    localparam L = 4;   // Upsample
    localparam M = 3;   // Downsample

    localparam PAR_IN  = 30;
    localparam PAR_OUT = PAR_IN*L/M;

    localparam N_PHASES = L;

    typedef data_t      [PAR_IN          - 1 : 0] par_din_t;
    typedef data_t      [PAR_OUT         - 1 : 0] par_dout_t;
    typedef coeff_bus_t [N_PHASES        - 1 : 0] coeff_phases_t;
    typedef data_t      [N_TAPS          - 2 : 0] mem_t;
    typedef data_t      [PAR_IN + N_TAPS - 2 : 0] regresor_t;

    // E_p[r] = h[r*L+p]. Cuatro fases de 8 taps, signed Q1.11.
    // Tap 0 corresponde a la muestra mas reciente de la ventana del FIR.
    localparam coeff_phases_t COEFFS_PHASE = '{
        0: '{
             0: 12'hFFB,
             1: 12'h013,
             2: 12'hFB5,
             3: 12'h0FE,
             4: 12'h7CD,
             5: 12'hF49,
             6: 12'h037,
             7: 12'hFF3
        },
        1: '{
             0: 12'hFF1,
             1: 12'h044,
             2: 12'hF0C,
             3: 12'h38E,
             4: 12'h629,
             5: 12'hEBA,
             6: 12'h061,
             7: 12'hFEB
        },
        2: '{
             0: 12'hFEB,
             1: 12'h061,
             2: 12'hEBA,
             3: 12'h629,
             4: 12'h38E,
             5: 12'hF0C,
             6: 12'h044,
             7: 12'hFF1
        },
        3: '{
             0: 12'hFF3,
             1: 12'h037,
             2: 12'hF49,
             3: 12'h7CD,
             4: 12'h0FE,
             5: 12'hFB5,
             6: 12'h013,
             7: 12'hFFB
        }
    };

endpackage : interp_poly_pkg
