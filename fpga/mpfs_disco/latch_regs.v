//polarfire configuration register leaf: plain flops with the asic reset values
`default_nettype none

module latch_regs #(
    parameter WORDS = 11,
    parameter ABITS = 4,
    parameter [16*WORDS-1:0] INV = {16'h0000, 16'h0000, 16'h0000, 16'h0000, 16'h0000,
                                    16'h0000, 16'h2020, 16'h1f00, 16'h0006, 16'h0020, 16'h0400}
) (
    input  wire                clk,
    input  wire                rst_n,
    input  wire                we,
    input  wire [ABITS-1:0]    waddr,
    input  wire [15:0]         wdata,
    output reg  [16*WORDS-1:0] q
);
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  q <= INV;
        else if (we) q[16 * waddr +: 16] <= wdata;
endmodule
