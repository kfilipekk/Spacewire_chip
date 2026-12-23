//polarfire gated ring oscillator and ripple divider for tdc calibration and
//v3.4 ring_cnt (0x8008). uses microchip bufd + syn_keep so synplify preserves
//the combinational loop.
`default_nettype none

module ring #(
    parameter STAGES = 31,
    parameter DIV    = 5
) (
    input  wire rst_n,
    input  wire en,
    output wire q
);
    (* syn_keep = 1 *) wire [STAGES-1:0] r;
    (* syn_keep = 1 *) wire              fb_n;

    //nand gate starts/stops the odd-stage ring cleanly
    assign fb_n = ~(en & r[STAGES-1]);
    (* syn_preserve = 1 *) BUFD u_en (.A(fb_n), .Y(r[0]));

    genvar i;
    generate
        for (i = 1; i < STAGES; i = i + 1) begin : g
            (* syn_keep = 1 *) wire inv_w;
            assign inv_w = ~r[i-1];
            (* syn_preserve = 1 *) BUFD u_inv (.A(inv_w), .Y(r[i]));
        end
    endgenerate

    wire [DIV:0] c;
    assign c[0] = r[STAGES-1];
    genvar j;
    generate
        for (j = 0; j < DIV; j = j + 1) begin : d
            reg t;
            always @(posedge c[j] or negedge rst_n)
                if (!rst_n) t <= 1'b0;
                else        t <= ~t;
            assign c[j+1] = ~t;
        end
    endgenerate
    assign q = c[DIV];
endmodule
