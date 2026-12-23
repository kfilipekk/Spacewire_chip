//plain flops on the fpga
module pin_copies #(
    parameter W = 90
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    always @(posedge clk or negedge rst_n)
        if (!rst_n) q <= 0;
        else q <= d;
endmodule

//voted three-copy flops on the fpga (plain single-copy fallback)
module tmr_copies #(
    parameter W = 1
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    always @(posedge clk or negedge rst_n)
        if (!rst_n) q <= 0;
        else q <= d;
endmodule
