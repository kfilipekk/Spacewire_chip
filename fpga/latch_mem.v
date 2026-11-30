//the program memory on the fpga, plain flops behind the same ports
`default_nettype none

module latch_mem #(
    parameter WORDS = 128,
    parameter ABITS = 7
) (
    input  wire                clk,
    input  wire                rst_n,
    input  wire                we,
    input  wire [ABITS-1:0]    waddr,
    input  wire [15:0]         wdata,
    output reg  [16*WORDS-1:0] q
);
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  q <= 0;
        else if (we) q[16 * waddr +: 16] <= wdata;
endmodule
