//the asic's delay line on the fpga: a chain of luts, slower and less even
//than buffers but calibrated the same way, by the ring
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
            (* keep *) LUT1 #(.INIT(2'b10)) u_dly (.I0(tap[i]), .F(tap[i+1]));
        end
    endgenerate

    always @(posedge clk)
        snap <= tap[N:1];
endmodule
