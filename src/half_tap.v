//half a tdc tap: one buf_1 in front of channel 2 when interleaved with
//channel 1, kept so synthesis does not wire it out
`default_nettype none

module half_tap (
    input  wire din,
    output wire dout
);

    (* keep *) sg13cmos5l_buf_1 u_htap (.A(din), .X(dout));

endmodule
