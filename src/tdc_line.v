//delay line sampled every clock, the thermometer code of how far an edge
//has run. a tap is two buf_1, 180 ps at the typical corner: one is under
//90 ps lightly loaded, and 192 of those fall short of a clock at the fast
//corner. kept, or synthesis would see a chain of buffers as a wire
`default_nettype none

module tdc_line #(
    parameter N = 192
) (
    input  wire         clk,
    input  wire         din,
    output reg  [N-1:0] snap
);

    wire [N:0] tap;
    assign tap[0] = din;

    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : g
            wire mid;
            (* keep *) sg13cmos5l_buf_1 u_dly (.A(tap[i]), .X(mid));
            (* keep *) sg13cmos5l_buf_1 u_dly2 (.A(mid), .X(tap[i+1]));
        end
    endgenerate

    always @(posedge clk)
        snap <= tap[N:1];

endmodule
