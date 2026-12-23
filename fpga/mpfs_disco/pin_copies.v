//polarfire pin_copies and v3.4 tmr_copies leaves.
//syn_preserve keeps all three register copies distinct through synplify pro.
`default_nettype none

module pin_copies #(
    parameter W = 90
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q /* synthesis syn_preserve=1 */
);
    always @(posedge clk or negedge rst_n)
        if (!rst_n) q <= {W{1'b0}};
        else        q <= d;
endmodule

module tmr_copies #(
    parameter W = 4
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output wire [W-1:0] q
);
    (* syn_preserve = 1 *) reg [W-1:0] c0;
    (* syn_preserve = 1 *) reg [W-1:0] c1;
    (* syn_preserve = 1 *) reg [W-1:0] c2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            c0 <= {W{1'b0}};
            c1 <= {W{1'b0}};
            c2 <= {W{1'b0}};
        end else begin
            c0 <= d;
            c1 <= d;
            c2 <= d;
        end
    end

    assign q = (c0 & c1) | (c0 & c2) | (c1 & c2);
endmodule
