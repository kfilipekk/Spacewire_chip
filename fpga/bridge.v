//uart to spi, so a pc on the tang nano's usb uart is the chip's host. the
//pc sends a length and that many bytes, they go out on spi with cs held,
//and what came back on miso goes back up the uart
`default_nettype none

module bridge #(
    parameter CLK_HZ = 27_000_000,
    parameter BAUD   = 115_200,
    parameter HALF   = 4             //spi half period in clocks
) (
    input  wire clk,
    input  wire rst_n,
    input  wire rx,
    output reg  tx,
    output reg  sck,
    output reg  mosi,
    output reg  cs_n,
    input  wire miso
);
    localparam BIT = CLK_HZ / BAUD;

    //uart receive
    reg [2:0]  rx_s;
    reg [15:0] rx_t;
    reg [3:0]  rx_n;
    reg [7:0]  rx_sh;
    reg        rx_busy, rx_ok;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            rx_s <= 3'b111; rx_busy <= 1'b0; rx_ok <= 1'b0;
            rx_t <= 0; rx_n <= 0; rx_sh <= 0;
        end else begin
            rx_s  <= {rx_s[1:0], rx};
            rx_ok <= 1'b0;
            if (!rx_busy) begin
                if (!rx_s[2]) begin
                    rx_busy <= 1'b1;
                    rx_t <= BIT / 2;
                    rx_n <= 0;
                end
            end else if (rx_t != 0) begin
                rx_t <= rx_t - 1'b1;
            end else begin
                rx_t <= BIT - 1;
                rx_n <= rx_n + 1'b1;
                if (rx_n >= 1 && rx_n <= 8)
                    rx_sh <= {rx_s[2], rx_sh[7:1]};
                if (rx_n == 9) begin
                    rx_busy <= 1'b0;
                    rx_ok   <= rx_s[2];
                end
            end
        end

    //uart transmit, a small queue in front so the spi never waits
    reg [7:0]  txq [0:255];
    reg [7:0]  tq_w, tq_r;
    reg [15:0] tx_t;
    reg [3:0]  tx_n;
    reg [9:0]  tx_sh;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            tx <= 1'b1; tq_r <= 0; tx_t <= 0; tx_n <= 0; tx_sh <= 10'h3ff;
        end else if (tx_n == 0) begin
            if (tq_r != tq_w) begin
                tx_sh <= {1'b1, txq[tq_r], 1'b0};
                tq_r  <= tq_r + 1'b1;
                tx_n  <= 10;
                tx_t  <= 0;
            end
        end else if (tx_t != 0) begin
            tx_t <= tx_t - 1'b1;
        end else begin
            tx    <= tx_sh[0];
            tx_sh <= {1'b1, tx_sh[9:1]};
            tx_n  <= tx_n - 1'b1;
            tx_t  <= BIT - 1;
        end

    //no reset, so it maps to block ram
    always @(posedge clk)
        if (push) txq[tq_w] <= got;

    //framing and the spi master, mode 0
    reg [7:0] left, sh, got;
    reg [3:0] bits;
    reg [3:0] ph;
    reg       have_len, busy, push;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            left <= 0; have_len <= 1'b0; busy <= 1'b0; push <= 1'b0;
            sck <= 1'b0; mosi <= 1'b0; cs_n <= 1'b1; sh <= 0; got <= 0;
            bits <= 0; ph <= 0; tq_w <= 0;
        end else begin
            if (push) begin
                tq_w <= tq_w + 1'b1;
                push <= 1'b0;
            end
            if (!busy && rx_ok) begin
                if (!have_len) begin
                    left <= rx_sh;
                    have_len <= rx_sh != 0;
                end else begin
                    sh <= rx_sh; bits <= 8; ph <= 0; busy <= 1'b1;
                    cs_n <= 1'b0;
                    mosi <= rx_sh[7];
                end
            end else if (busy) begin
                ph <= ph + 1'b1;
                if (ph == HALF - 1) begin
                    sck <= 1'b1;
                    got <= {got[6:0], miso};
                end else if (ph == 2 * HALF - 1) begin
                    sck  <= 1'b0;
                    ph   <= 0;
                    sh   <= {sh[6:0], 1'b0};
                    mosi <= sh[6];
                    bits <= bits - 1'b1;
                    if (bits == 1) begin
                        busy <= 1'b0;
                        push <= 1'b1;
                        left <= left - 1'b1;
                        if (left == 1) begin
                            have_len <= 1'b0;
                            cs_n <= 1'b1;
                        end
                    end
                end
            end
        end
endmodule
