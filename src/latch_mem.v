//program memory as latches with a reset, little over half a flop, and it
//comes up cleared. a write is registered, then the word's clock gate opens
//its latches for the high half of the next clock, while the registered data
//sits still. every word comes out flat for the read muxes in prog_mem.vhdl
`default_nettype none

module latch_mem #(
    parameter WORDS = 128,
    parameter ABITS = 7
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  we,
    input  wire [ABITS-1:0]      waddr,
    input  wire [15:0]           wdata,
    output wire [16*WORDS-1:0]   q
);
    reg             w;
    reg [ABITS-1:0] a;
    reg [15:0]      d;
    always @(posedge clk) begin
        w <= we;
        if (we) begin
            a <= waddr;
            d <= wdata;
        end
    end

    genvar k, b;
    generate
        for (k = 0; k < WORDS; k = k + 1) begin : wd
            wire g;
            (* keep *) sg13cmos5l_lgcp_1 u_g (.CLK(clk), .GATE(w && a == k), .GCLK(g));
            for (b = 0; b < 16; b = b + 1) begin : bt
                (* keep *) sg13cmos5l_dlhrq_1 u_l (.D(d[b]), .GATE(g), .RESET_B(rst_n),
                                                   .Q(q[16 * k + b]));
            end
        end
    endgenerate
endmodule
