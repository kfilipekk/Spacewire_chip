//digital to time converter in front of uo[2]: a short lead, then eight
//binary weighted stages, stage k 2^k units, each either passed through or
//bypassed by its mux. a unit is four inv_1, an even count, so a rising and
//a falling edge go through the same cells and see the same delay. at
//about 23 ps an inverter at the fast corner, 255 units is 23 ns, more than
//a clock. the lead lets the select settle before an edge reaches the first
//mux. kept, or synthesis would see pairs of inverters as wires
`default_nettype none

module dtc #(
    parameter UNIT = 4,  //inverters a unit, even
    parameter LEAD = 4   //inverters before the first stage, even
) (
    input  wire       din,
    input  wire [7:0] sel,
    output wire       dout
);

    wire [LEAD:0] l;
    assign l[0] = din;

    genvar i, k;
    generate
        for (i = 0; i < LEAD; i = i + 1) begin : lead
            (* keep *) sg13cmos5l_inv_1 u_dinv (.A(l[i]), .Y(l[i+1]));
        end
    endgenerate

    wire [8:0] s;
    assign s[0] = l[LEAD];

    generate
        for (k = 0; k < 8; k = k + 1) begin : g
            wire [(UNIT << k):0] c;
            assign c[0] = s[k];
            for (i = 0; i < (UNIT << k); i = i + 1) begin : d
                (* keep *) sg13cmos5l_inv_1 u_dinv (.A(c[i]), .Y(c[i+1]));
            end
            (* keep *) sg13cmos5l_mux2_1 u_dmux (.A0(s[k]), .A1(c[UNIT << k]), .S(sel[k]), .X(s[k+1]));
        end
    endgenerate

    assign dout = s[8];

endmodule
