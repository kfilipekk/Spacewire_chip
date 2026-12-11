//4-bit symmetric vernier delay trimmer: four binary weighted stages of even
//sg13cmos5l_inv_1 pairs (unit = 2 inverters, 0..15 units = 0..30 inverters),
//each passed through or bypassed by a kept sg13cmos5l_mux2_1. even inverter
//counts keep rise and fall matched across corners. used on tdc ch2 interleave
//and uo[3] (pin 5) skew alignment
`default_nettype none

module vernier_trim #(
    parameter UNIT = 2  //inverters per unit, even
) (
    input  wire       din,
    input  wire [3:0] sel,
    output wire       dout
);

    wire [4:0] s;
    assign s[0] = din;

    genvar i, k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : g
            wire [(UNIT << k):0] c;
            assign c[0] = s[k];
            for (i = 0; i < (UNIT << k); i = i + 1) begin : d
                (* keep *) sg13cmos5l_inv_1 u_vinv (.A(c[i]), .Y(c[i + 1]));
            end
            (* keep *) sg13cmos5l_mux2_1 u_vmux (.A0(s[k]), .A1(c[UNIT << k]), .S(sel[k]), .X(s[k + 1]));
        end
    endgenerate

    assign dout = s[4];

endmodule
