//the three copies of the pin bits that reach a pad, as kept flops. in
//plain mode nothing tells the copies apart, so synthesis would merge them
//back into one register. tmr_copies below is the same for the host port's
//frame state and the voted control flops, with the vote
`default_nettype none

module pin_copies #(
    parameter W = 90
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output wire [W-1:0] q
);
    genvar i;
    generate
        for (i = 0; i < W; i = i + 1) begin : b
            (* keep *) sg13cmos5l_dfrbpq_1 u_f (.CLK(clk), .D(d[i]), .RESET_B(rst_n), .Q(q[i]));
        end
    endgenerate
endmodule

//three kept copies of W flops that all take d, and their 2 of 3 vote. an
//upset in one copy is outvoted, and written over on the next clock
module tmr_copies #(
    parameter W = 4
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output wire [W-1:0] q
);
    wire [W-1:0] c0, c1, c2;
    genvar i;
    generate
        for (i = 0; i < W; i = i + 1) begin : b
            (* keep *) sg13cmos5l_dfrbpq_1 u_0 (.CLK(clk), .D(d[i]), .RESET_B(rst_n), .Q(c0[i]));
            (* keep *) sg13cmos5l_dfrbpq_1 u_1 (.CLK(clk), .D(d[i]), .RESET_B(rst_n), .Q(c1[i]));
            (* keep *) sg13cmos5l_dfrbpq_1 u_2 (.CLK(clk), .D(d[i]), .RESET_B(rst_n), .Q(c2[i]));
        end
    endgenerate
    assign q = (c0 & c1) | (c0 & c2) | (c1 & c2);

`ifdef FORMAL
    //proved by formal/tmr.sby from any copies: two that agree are the
    //value, a clock later all three agree, and the value is the last d
    reg past = 1'b0;
    always @(posedge clk) past <= 1'b1;
    always @* begin
        if (c0 == c1) pair_01: assert (q == c0);
        if (c0 == c2) pair_02: assert (q == c0);
        if (c1 == c2) pair_12: assert (q == c1);
    end
    always @(posedge clk) begin
        if (past) scrub: assert (c0 == c1 && c1 == c2);
        if (past && rst_n && $past(rst_n)) takes_d: assert (q == $past(d));
    end
`endif
endmodule
