//behavioural ihp sg13cmos5l cells for the gate level upset campaign. every
//cell has a flip reg xored onto its output, a single event transient while
//it is set, and every state element keeps its state in a reg q that the
//campaign can flip, an upset. no delays: a transient
//only matters if it is still there at a clock edge, as on silicon to a first
//order. the ring oscillator's cells are the exception, it would spin at zero
//delay. tb.scrub sets every state element unknown, as at power up, and
//tb.save and tb.load keep and put back every state in slot tb.slot, so one
//simulation can run many experiments from one load
`timescale 1ns / 1ps

module sg13cmos5l_a21oi_1 (input wire A1, input wire A2, input wire B1, output wire Y);
    reg flip = 1'b0;
    assign Y = (~((A1 & A2) | B1)) ^ flip;
endmodule

module sg13cmos5l_a21oi_2 (input wire A1, input wire A2, input wire B1, output wire Y);
    reg flip = 1'b0;
    assign Y = (~((A1 & A2) | B1)) ^ flip;
endmodule

module sg13cmos5l_a21o_1 (input wire A1, input wire A2, input wire B1, output wire X);
    reg flip = 1'b0;
    assign X = ((A1 & A2) | B1) ^ flip;
endmodule

module sg13cmos5l_a21o_2 (input wire A1, input wire A2, input wire B1, output wire X);
    reg flip = 1'b0;
    assign X = ((A1 & A2) | B1) ^ flip;
endmodule

module sg13cmos5l_and2_1 (input wire A, input wire B, output wire X);
    reg flip = 1'b0;
    assign X = (A & B) ^ flip;
endmodule

module sg13cmos5l_and3_1 (input wire A, input wire B, input wire C, output wire X);
    reg flip = 1'b0;
    assign X = (A & B & C) ^ flip;
endmodule

module sg13cmos5l_and4_1 (input wire A, input wire B, input wire C, input wire D, output wire X);
    reg flip = 1'b0;
    assign X = (A & B & C & D) ^ flip;
endmodule

module sg13cmos5l_or2_1 (input wire A, input wire B, output wire X);
    reg flip = 1'b0;
    assign X = (A | B) ^ flip;
endmodule

module sg13cmos5l_or2_2 (input wire A, input wire B, output wire X);
    reg flip = 1'b0;
    assign X = (A | B) ^ flip;
endmodule

module sg13cmos5l_or3_1 (input wire A, input wire B, input wire C, output wire X);
    reg flip = 1'b0;
    assign X = (A | B | C) ^ flip;
endmodule

module sg13cmos5l_or4_1 (input wire A, input wire B, input wire C, input wire D, output wire X);
    reg flip = 1'b0;
    assign X = (A | B | C | D) ^ flip;
endmodule

module sg13cmos5l_nand2_1 (input wire A, input wire B, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A & B)) ^ flip;
endmodule

module sg13cmos5l_nand2_2 (input wire A, input wire B, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A & B)) ^ flip;
endmodule

module sg13cmos5l_nand2b_1 (input wire A_N, input wire B, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(~A_N & B)) ^ flip;
endmodule

module sg13cmos5l_nand3b_1 (input wire A_N, input wire B, input wire C, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(~A_N & B & C)) ^ flip;
endmodule

module sg13cmos5l_nor2_1 (input wire A, input wire B, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | B)) ^ flip;
endmodule

module sg13cmos5l_nor2_2 (input wire A, input wire B, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | B)) ^ flip;
endmodule

module sg13cmos5l_nor2b_1 (input wire A, input wire B_N, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | ~B_N)) ^ flip;
endmodule

module sg13cmos5l_nor2b_2 (input wire A, input wire B_N, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | ~B_N)) ^ flip;
endmodule

module sg13cmos5l_nor3_1 (input wire A, input wire B, input wire C, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | B | C)) ^ flip;
endmodule

module sg13cmos5l_nor3_2 (input wire A, input wire B, input wire C, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | B | C)) ^ flip;
endmodule

module sg13cmos5l_nor4_1 (input wire A, input wire B, input wire C, input wire D, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | B | C | D)) ^ flip;
endmodule

module sg13cmos5l_nor4_2 (input wire A, input wire B, input wire C, input wire D, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A | B | C | D)) ^ flip;
endmodule

module sg13cmos5l_xor2_1 (input wire A, input wire B, output wire X);
    reg flip = 1'b0;
    assign X = (A ^ B) ^ flip;
endmodule

module sg13cmos5l_xnor2_1 (input wire A, input wire B, output wire Y);
    reg flip = 1'b0;
    assign Y = (~(A ^ B)) ^ flip;
endmodule

module sg13cmos5l_inv_1 (input wire A, output wire Y);
    reg flip = 1'b0;
    assign Y = (~A) ^ flip;
endmodule

module sg13cmos5l_inv_2 (input wire A, output wire Y);
    reg flip = 1'b0;
    assign Y = (~A) ^ flip;
endmodule

module sg13cmos5l_inv_4 (input wire A, output wire Y);
    reg flip = 1'b0;
    assign Y = (~A) ^ flip;
endmodule

module sg13cmos5l_inv_8 (input wire A, output wire Y);
    reg flip = 1'b0;
    assign Y = (~A) ^ flip;
endmodule

module sg13cmos5l_buf_1 (input wire A, output wire X);
    reg flip = 1'b0;
    assign X = (A) ^ flip;
endmodule

module sg13cmos5l_buf_2 (input wire A, output wire X);
    reg flip = 1'b0;
    assign X = (A) ^ flip;
endmodule

module sg13cmos5l_buf_4 (input wire A, output wire X);
    reg flip = 1'b0;
    assign X = (A) ^ flip;
endmodule

module sg13cmos5l_buf_8 (input wire A, output wire X);
    reg flip = 1'b0;
    assign X = (A) ^ flip;
endmodule

module sg13cmos5l_buf_16 (input wire A, output wire X);
    reg flip = 1'b0;
    assign X = (A) ^ flip;
endmodule

module sg13cmos5l_dlygate4sd3_1 (input wire A, output wire X);
    reg flip = 1'b0;
    assign X = (A) ^ flip;
endmodule

module sg13cmos5l_mux2_1 (input wire A0, input wire A1, input wire S, output wire X);
    reg flip = 1'b0;
    assign X = (S ? A1 : A0) ^ flip;
endmodule

module sg13cmos5l_mux2_2 (input wire A0, input wire A1, input wire S, output wire X);
    reg flip = 1'b0;
    assign X = (S ? A1 : A0) ^ flip;
endmodule

module sg13cmos5l_mux4_1 (input wire A0, input wire A1, input wire A2, input wire A3, input wire S0, input wire S1, output wire X);
    reg flip = 1'b0;
    assign X = (S1 ? (S0 ? A3 : A2) : (S0 ? A1 : A0)) ^ flip;
endmodule

module sg13cmos5l_tiehi (output wire L_HI);
    reg flip = 1'b0;
    assign L_HI = 1'b1 ^ flip;
endmodule

module sg13cmos5l_dfrbpq_1 (input wire CLK, input wire D, input wire RESET_B, output wire Q);
    reg q, flip = 1'b0;
    always @(posedge CLK or negedge RESET_B)
        if (!RESET_B) q <= 1'b0;
        else q <= D;
    always @(posedge tb.scrub) q <= 1'bx;
    reg [1:0] snap;
    always @(posedge tb.save) snap[tb.slot] = q;
    always @(posedge tb.load) q = snap[tb.slot];
    assign Q = q ^ flip;
endmodule

module sg13cmos5l_dfrbpq_2 (input wire CLK, input wire D, input wire RESET_B, output wire Q);
    reg q, flip = 1'b0;
    always @(posedge CLK or negedge RESET_B)
        if (!RESET_B) q <= 1'b0;
        else q <= D;
    always @(posedge tb.scrub) q <= 1'bx;
    reg [1:0] snap;
    always @(posedge tb.save) snap[tb.slot] = q;
    always @(posedge tb.load) q = snap[tb.slot];
    assign Q = q ^ flip;
endmodule

module sg13cmos5l_dlhrq_1 (input wire D, input wire GATE, input wire RESET_B, output wire Q);
    reg q, flip = 1'b0;
    always @(D or GATE or RESET_B)
        if (!RESET_B) q = 1'b0;
        else if (GATE) q = D;
    always @(posedge tb.scrub) q = 1'bx;
    reg [1:0] snap;
    always @(posedge tb.save) snap[tb.slot] = q;
    always @(posedge tb.load) q = snap[tb.slot];
    assign Q = q ^ flip;
endmodule

module sg13cmos5l_lgcp_1 (input wire CLK, input wire GATE, output wire GCLK);
    reg q, flip = 1'b0;
    always @(CLK or GATE)
        if (!CLK) q = GATE;
    always @(posedge tb.scrub) q = 1'bx;
    reg [1:0] snap;
    always @(posedge tb.save) snap[tb.slot] = q;
    always @(posedge tb.load) q = snap[tb.slot];
    assign GCLK = (CLK & q) ^ flip;
endmodule

//the ring's cells with test/cells.v's delays
module seu_ring_inv (input wire A, output wire Y);
    reg flip = 1'b0;
    assign #0.045 Y = ~A ^ flip;
endmodule

module seu_ring_nand (input wire A, input wire B, output wire Y);
    reg flip = 1'b0;
    assign #14.150 Y = ~(A & B) ^ flip;
endmodule
