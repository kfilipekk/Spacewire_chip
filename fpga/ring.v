//the ring oscillator in luts, gated, and a ripple divider
`default_nettype none

module ring #(
    parameter STAGES = 31,
    parameter DIV    = 5
) (
    input  wire rst_n,
    input  wire en,
    output wire q
);
    (* keep *) wire [STAGES-1:0] r;

    (* keep *) LUT2 #(.INIT(4'b0111)) u_en (.I0(en), .I1(r[STAGES-1]), .F(r[0]));
    genvar i;
    generate
        for (i = 1; i < STAGES; i = i + 1) begin : g
            (* keep *) LUT1 #(.INIT(2'b01)) u_inv (.I0(r[i-1]), .F(r[i]));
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
