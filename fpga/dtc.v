//the dtc on the fpga: no inverter chain to speak of, the edge goes straight
//through and the code only reads back
`default_nettype none

module dtc #(
    parameter UNIT = 4,
    parameter LEAD = 4
) (
    input  wire       din,
    input  wire [7:0] sel,
    output wire       dout
);
    assign dout = din;
endmodule
