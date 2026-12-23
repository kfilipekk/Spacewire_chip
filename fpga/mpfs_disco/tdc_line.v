//polarfire tdc delay line: ari1 carry chain (use_ari1=1) or clean register
//chain fallback (use_ari1=0) for day-1 bring-up before carry placement tuning.
//stride=1 samples every ari1 tap; set stride=3 if code-density cal sees holes.
`default_nettype none

module tdc_line #(
    parameter N        = 192,
    parameter USE_ARI1 = 1,
    parameter STRIDE   = 1
) (
    input  wire         clk,
    input  wire         din,
    output wire [N-1:0] snap
);
    localparam TOTAL = N * STRIDE;

    generate
        if (USE_ARI1) begin : g_ari1
            (* syn_keep = 1 *) wire [TOTAL:0]   carry;
            (* syn_keep = 1 *) wire [TOTAL-1:0] tap_s;
            (* syn_keep = 1 *) wire             chain_tail;

            //launch din into fast carry chain via microchip fcinit_buff
            FCINIT_BUFF u_fcinit (
                .A (din),
                .Y (carry[0])
            );

            genvar k;
            for (k = 0; k < TOTAL; k = k + 1) begin : g_tap
                //init=20'h80000: p=1 (fco=fci), y=0 (s=fci) per ds50003078c
                (* syn_preserve = 1 *) ARI1 #(
                    .INIT(20'h80000)
                ) u_ari (
                    .A   (1'b0),
                    .B   (1'b0),
                    .C   (1'b0),
                    .D   (1'b0),
                    .FCI (carry[k]),
                    .Y   (),
                    .S   (tap_s[k]),
                    .FCO (carry[k+1])
                );
            end

            FCEND_BUFF u_fcend (
                .A (carry[TOTAL]),
                .Y (chain_tail)
            );

            //sample every stride-th tap with preserved polarfire sle flops
            genvar i;
            for (i = 0; i < N; i = i + 1) begin : g_ff
                (* syn_preserve = 1 *) SLE u_snap (
                    .D   (tap_s[i * STRIDE]),
                    .CLK (clk),
                    .EN  (1'b1),
                    .ALn (1'b1),
                    .ADn (1'b1),
                    .SLn (1'b1),
                    .SD  (1'b0),
                    .LAT (1'b0),
                    .Q   (snap[i])
                );
            end
        end else begin : g_fb
            //day-1 fallback: clean shift register (no carry primitive dependency)
            reg [N-1:0] sh;
            always @(posedge clk)
                sh <= {sh[N-2:0], din};
            assign snap = sh;
        end
    endgenerate
endmodule
