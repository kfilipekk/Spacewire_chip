//inverter ring and a ripple divider, free running against the clock. the
//divided edges land at random points in a clock, so the longest delay line
//count they make is the taps a clock, which is how the tdc calibrates
`default_nettype none

module ring #(
    parameter STAGES = 31,  //odd, the nand counts as one
    parameter DIV    = 5
) (
    input  wire rst_n,
    input  wire en,
    output wire q
);

    wire [STAGES-1:0] r;

    (* keep *) sg13cmos5l_nand2_1 u_en (.A(en), .B(r[STAGES-1]), .Y(r[0]));

    genvar i;
    generate
        for (i = 1; i < STAGES; i = i + 1) begin : g
            (* keep *) sg13cmos5l_inv_1 u_inv (.A(r[i-1]), .Y(r[i]));
        end
    endgenerate

    //each flop toggles on the one before, so only the ring itself is fast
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
