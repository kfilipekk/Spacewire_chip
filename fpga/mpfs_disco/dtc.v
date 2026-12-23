//polarfire dtc leaf for uo[2]: clean pass-through fallback (use_iod=0) for
//day-1 bring-up, or polarfire iod dynamic tx delay line (use_iod=1, 128 taps
//at ~25 ps/tap nominal, ~3.175 ns span per ug0686). for full-clock sweeps
//(evil bus), drive a dedicated pf_ccc output with dynamic phase_rotate.
`default_nettype none

module dtc #(
    parameter UNIT    = 4,
    parameter LEAD    = 4,
    parameter USE_IOD = 0
) (
    input  wire       din,
    input  wire [7:0] sel,
    output wire       dout
);
    wire _unused = ^sel;

    generate
        if (USE_IOD) begin : g_iod
            //static-pad note: iod must feed a top-level outbuf directly;
            //use dtc_iod_ctrl in mpfs_disco_top when routing uo[2] via iod.
            (* syn_keep = 1 *) BUFD u_buf (.A(din), .Y(dout));
        end else begin : g_pass
            assign dout = din;
        end
    endgenerate
endmodule

//optional dynamic tx iod delay tracker for uo[2] at the top-level pad ring.
//tracks target[6:0] (0..127 taps, ~25 ps/tap) using verified polarfire iod
//ports (delay_line_mode=2'b10, dyn_delay_line_en=1'b1).
module dtc_iod_pad (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       din,
    input  wire [6:0] target,
    output wire       pad_out,
    output wire       out_of_range
);
    reg [6:0] cur;
    reg       loaded;
    reg       mv, dir, ld;
    wire      iod_tx;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cur    <= 7'd0;
            loaded <= 1'b0;
            mv     <= 1'b0;
            dir    <= 1'b1;
            ld     <= 1'b0;
        end else begin
            mv <= 1'b0;
            ld <= 1'b0;
            if (!loaded) begin
                //reload initial delay after arst_n release per ug0686
                ld     <= 1'b1;
                loaded <= 1'b1;
            end else if (mv) begin
                //1-clock low gap between rising edges on delay_line_move
                mv <= 1'b0;
            end else if (cur < target) begin
                dir <= 1'b1;
                mv  <= 1'b1;
                cur <= cur + 7'd1;
            end else if (cur > target) begin
                dir <= 1'b0;
                mv  <= 1'b1;
                cur <= cur - 7'd1;
            end
        end
    end

    IOD #(
        .DATA_RATE         (100.0),
        .FORMAL_NAME       ("DTC_UO2_TX"),
        .INTERFACE_NAME    ("TX_DDR_G_C"),
        .DELAY_LINE_SIMULATION_MODE("ENABLED"),
        .RESERVED_0        (1'b0),
        .RX_CLK_EN         (1'b0),
        .RX_CLK_INV        (1'b0),
        .TX_CLK_EN         (1'b1),
        .TX_CLK_INV        (1'b0),
        .HS_IO_CLK_SEL     (3'b000),
        .QDR_EN            (1'b0),
        .EDGE_DETECT_EN    (1'b0),
        .DELAY_LINE_MODE   (2'b10),
        .RX_MODE           (4'b0000),
        .EYE_MONITOR_MODE  (1'b0),
        .DYN_DELAY_LINE_EN (1'b1),
        .FIFO_WR_EN        (1'b0),
        .EYE_MONITOR_EN    (1'b0),
        .TX_MODE           (7'b0000001),
        .TX_CLK_SEL        (2'b00),
        .TX_OE_MODE        (3'b111),
        .TX_OE_CLK_INV     (1'b0),
        .RX_DELAY_VAL      (8'd0),
        .RX_DELAY_VAL_X2   (1'b0),
        .TX_DELAY_VAL      (8'd0),
        .EYE_MONITOR_WIDTH (3'b001),
        .EYE_MONITOR_WIDTH_SRC(1'b0),
        .CDR_EN            (1'b0),
        .CDR_CLK_SEL       (3'b000)
    ) u_iod (
        .EYE_MONITOR_EARLY (),
        .EYE_MONITOR_LATE  (),
        .RX_DATA           (),
        .DELAY_LINE_OUT_OF_RANGE(out_of_range),
        .TX_DATA           ({7'd0, din}),
        .OE_DATA           (4'b1111),
        .RX_BIT_SLIP       (1'b0),
        .EYE_MONITOR_CLEAR_FLAGS(1'b0),
        .DELAY_LINE_MOVE   (mv),
        .DELAY_LINE_DIRECTION(dir),
        .DELAY_LINE_LOAD   (ld),
        .RX_CLK            (1'b0),
        .TX_CLK            (clk),
        .ODT_EN            (1'b0),
        .INFF_SL           (1'b0),
        .INFF_EN           (1'b0),
        .OUTFF_SL          (1'b0),
        .OUTFF_EN          (1'b1),
        .AL_N              (rst_n),
        .OEFF_LAT_N        (1'b1),
        .OEFF_SD_N         (1'b1),
        .OEFF_AD_N         (1'b1),
        .INFF_LAT_N        (1'b1),
        .INFF_SD_N         (1'b1),
        .INFF_AD_N         (1'b1),
        .OUTFF_LAT_N       (1'b1),
        .OUTFF_SD_N        (1'b1),
        .OUTFF_AD_N        (1'b1),
        .RX_P              (1'b0),
        .RX_N              (1'b0),
        .TX_DATA_9         (1'b0),
        .TX_DATA_8         (1'b0),
        .ARST_N            (rst_n),
        .RX_SYNC_RST       (1'b0),
        .TX_SYNC_RST       (1'b0),
        .HS_IO_CLK         (6'd0),
        .RX_DQS_90         (2'd0),
        .TX_DQS            (1'b0),
        .TX_DQS_270        (1'b0),
        .FIFO_WR_PTR       (3'd0),
        .FIFO_RD_PTR       (3'd0),
        .TX                (iod_tx),
        .OE                (),
        .CDR_CLK           (1'b0),
        .CDR_NEXT_CLK      (1'b0),
        .EYE_MONITOR_LANE_WIDTH(3'd0),
        .DDR_DO_READ       (),
        .CDR_CLK_A_SEL_8   (1'b0),
        .CDR_CLK_A_SEL_9   (1'b0),
        .CDR_CLK_A_SEL_10  (1'b0),
        .CDR_CLK_B_SEL     (11'd0),
        .SWITCH            (1'b0),
        .CDR_CLR_NEXT_CLK_N(1'b1)
    );

    OUTBUF u_obuf (.D(iod_tx), .PAD(pad_out));
endmodule
