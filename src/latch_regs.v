//an engine's configuration, written by the host before a run and only read
//by the engine, as latches with a reset: well under half a flop and its
//hold mux. a word's clock gate opens on the write strobe while the bus data
//sits still. the words are host registers 1-7 and 13-16, only the bits a
//field uses are built, and a bit in INV resets to 1 (counts of 1, shifting
//right, wrap at 31, thresholds of 32)
`default_nettype none

module latch_regs #(
    parameter WORDS = 11,
    parameter ABITS = 4,
    parameter [16*WORDS-1:0] USED = {16'h01ff, 16'h01ff, 16'hffff, 16'hffff, 16'hffff,
                                     16'hffff, 16'h3f3f, 16'h3f3f, 16'h07ff, 16'h7fff, 16'hffff},
    parameter [16*WORDS-1:0] INV  = {16'h0000, 16'h0000, 16'h0000, 16'h0000, 16'h0000,
                                     16'h0000, 16'h2020, 16'h1f00, 16'h0006, 16'h0020, 16'h0400}
) (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 we,
    input  wire [ABITS-1:0]     waddr,
    input  wire [15:0]          wdata,
    output wire [16*WORDS-1:0]  q
);
    genvar k, b;
    generate
        for (k = 0; k < WORDS; k = k + 1) begin : wd
            wire g;
            (* keep *) sg13cmos5l_lgcp_1 u_g (.CLK(clk), .GATE(we && waddr == k), .GCLK(g));
            for (b = 0; b < 16; b = b + 1) begin : bt
                if (USED[16 * k + b]) begin : u
                    wire l;
                    (* keep *) sg13cmos5l_dlhrq_1 u_l (.D(wdata[b] ^ INV[16 * k + b]), .GATE(g),
                                                       .RESET_B(rst_n), .Q(l));
                    assign q[16 * k + b] = l ^ INV[16 * k + b];
                end else begin : n
                    assign q[16 * k + b] = 1'b0;
                end
            end
        end
    endgenerate
endmodule
