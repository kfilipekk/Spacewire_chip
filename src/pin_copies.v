//the three copies of the pin bits that reach a pad, as kept flops. in
//plain mode nothing tells the copies apart, so synthesis would merge them
//back into one register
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
