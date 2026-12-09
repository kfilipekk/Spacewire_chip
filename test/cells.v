//rtl stand-ins for the hand placed cells, with typical delays so the delay
//line behaves. gate level runs use the pdk models instead
`timescale 1ns / 1ps
`ifndef BUF_NS
`define BUF_NS 0.090
`endif

module sg13cmos5l_buf_1 (input wire A, output wire X);
    assign #(`BUF_NS) X = A;
endmodule

//an inverter, half a buffer, for the dtc and the ring
`ifndef INV_NS
`define INV_NS 0.045
`endif

module sg13cmos5l_inv_1 (input wire A, output wire Y);
    assign #(`INV_NS) Y = ~A;
endmodule

//the ring's nand carries most of its half period, 15.5 ns with the 30
//inverters, slower than the real ring so a sim of it has fewer events.
//its edges still land all over a clock
`ifndef NAND_NS
`define NAND_NS 14.150
`endif

module sg13cmos5l_nand2_1 (input wire A, input wire B, output wire Y);
    assign #(`NAND_NS) Y = ~(A & B);
endmodule

//the dtc's stage muxes, no delay of their own: every path has all eight
module sg13cmos5l_mux2_1 (input wire A0, input wire A1, input wire S, output wire X);
    assign X = S ? A1 : A0;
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

//flop for the pin register copies
module sg13cmos5l_dfrbpq_1 (input wire CLK, input wire D, input wire RESET_B, output reg Q);
    always @(posedge CLK or negedge RESET_B)
        if (!RESET_B) Q <= 1'b0;
        else Q <= D;
endmodule
