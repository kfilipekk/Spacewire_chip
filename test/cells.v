//rtl stand-ins for the hand placed cells, with typical delays so the delay
//line behaves. gate level runs use the pdk models instead
`timescale 1ns / 1ps
`ifndef BUF_NS
`define BUF_NS 0.090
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

//clock gate and latch for the program memory
module sg13cmos5l_lgcp_1 (input wire CLK, input wire GATE, output wire GCLK);
    reg en;
    always @(CLK or GATE)
        if (!CLK) en = GATE;
    assign GCLK = CLK & en;
endmodule

module sg13cmos5l_dlhq_1 (input wire D, input wire GATE, output wire Q);
    reg q;
    always @(D or GATE)
        if (GATE) q = D;
    assign Q = q;
endmodule

module sg13cmos5l_dlhrq_1 (input wire D, input wire GATE, input wire RESET_B, output wire Q);
    reg q;
    always @(D or GATE or RESET_B)
        if (!RESET_B) q = 1'b0;
        else if (GATE) q = D;
    assign Q = q;
endmodule
