//polarfire stand-in for the 4-bit vernier phase/skew trimmer.
//use_bufd=0 is pass-through (day-1); use_bufd=1 uses preserved microchip bufd taps.
`default_nettype none

module vernier_trim #(
    parameter USE_BUFD = 0
) (
    input  wire       din,
    input  wire [3:0] sel,
    output wire       dout
);
    generate
        if (USE_BUFD) begin : g_bufd
            (* syn_keep = 1 *) wire [15:0] d;
            assign d[0] = din;
            genvar i;
            for (i = 0; i < 15; i = i + 1) begin : g_st
                (* syn_preserve = 1 *) BUFD u_d (.A(d[i]), .Y(d[i+1]));
            end
            assign dout = d[sel];
        end else begin : g_pass
            wire _unused = ^sel;
            assign dout = din;
        end
    endgenerate
endmodule
