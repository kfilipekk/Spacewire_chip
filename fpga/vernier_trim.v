//fpga stand-in for the 4-bit vernier phase/skew trimmer (pass-through)
`default_nettype none

module vernier_trim (
    input  wire       din,
    input  wire [3:0] sel,
    output wire       dout
);
    wire _unused = ^sel;
    assign dout = din;
endmodule
