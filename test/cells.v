//rtl stand-ins for the hand placed cells, with typical delays so the delay
//line behaves. gate level runs use the pdk models instead
`timescale 1ns / 1ps
`ifndef BUF_NS
`define BUF_NS 0.150
`endif

module sg13cmos5l_buf_1 (input wire A, output wire X);
    assign #(`BUF_NS) X = A;
endmodule

//the ring oscillator's cells. slower than the real ones so a sim of it
//has fewer events, its edges still land all over a clock
`ifndef RING_NS
`define RING_NS 0.500
`endif

module sg13cmos5l_inv_1 (input wire A, output wire Y);
    assign #(`RING_NS) Y = ~A;
endmodule

module sg13cmos5l_nand2_1 (input wire A, input wire B, output wire Y);
    assign #(`RING_NS) Y = ~(A & B);
endmodule
