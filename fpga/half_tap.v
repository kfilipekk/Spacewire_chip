//half a tdc tap on the fpga: no half-lut delay, the edge goes straight
//through
`default_nettype none

module half_tap (
    input  wire din,
    output wire dout
);
    assign dout = din;
endmodule
