//delay line of N buf_1 cells sampled every clock, the thermometer code of
//how far an edge has run. kept, or synthesis would see a chain of buffers
//as a wire and delete it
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
            (* keep *) sg13cmos5l_buf_1 u_dly (.A(tap[i]), .X(tap[i+1]));
        end
    endgenerate

    always @(posedge clk)
        snap <= tap[N:1];

endmodule
