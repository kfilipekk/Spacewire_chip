//the chip on a tang nano 9k at 27 mhz with two engines, the pc as its host
//through the usb uart. pins: pps and pins 0-3 in, 4-9 out, 10-17 both
`default_nettype none

module pemu_fpga (
    input  wire       clk,
    input  wire       btn_s1,
    input  wire       uart_rx,
    output wire       uart_tx,
    input  wire       pps,
    input  wire [3:0] pin_in,
    output wire [5:0] pin_out,
    inout  wire [7:0] pin_io,
    output wire [5:0] led
);
    //reset for a while after power up, and on s1
    reg [15:0] por = 0;
    always @(posedge clk)
        if (!btn_s1) por <= 0;
        else if (!por[15]) por <= por + 1'b1;
    wire rst_n = por[15];

    wire sck, mosi, cs_n;
    wire [7:0] uo, uio_out, uio_oe;

    bridge u_br (.clk(clk), .rst_n(rst_n), .rx(uart_rx), .tx(uart_tx),
                 .sck(sck), .mosi(mosi), .cs_n(cs_n), .miso(uo[0]));

    tt_um_kfilipekk_pemu u_chip (
        .ui_in({pin_in, pps, cs_n, mosi, sck}), .uo_out(uo),
        .uio_in(pin_io), .uio_out(uio_out), .uio_oe(uio_oe),
        .ena(1'b1), .clk(clk), .rst_n(rst_n)
    );

    assign pin_out = uo[7:2];
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : io
            assign pin_io[i] = uio_oe[i] ? uio_out[i] : 1'bz;
        end
    endgenerate

    assign led = ~{uo[1], cs_n, pps, uo[2], uio_oe[0], rst_n};
endmodule
