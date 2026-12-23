//mode a (exact asic twin) for the microchip polarfire soc discovery kit
//(mpfs-disco-kit, mpfs095t-1fcsg325e).
//runs unmodified tt_um_kfilipekk_pemu at 50 mhz from onboard osc x3 (r18).
//host spi comes from either the usb-c ft4232h ch d uart bridge (dip1 off)
//or an external spi master on mikrobus j5 (dip1 on).
//pressing physical pushbutton sw1 (t19, active-low) sends the exact v3.4
//[s0] spi frame (addr=0x8018, wdat=0x2003 -> copy 1 pin 4 bist flip) while
//the host spi bus is idle, so the exact same demo works on real silicon.
`default_nettype none

module mpfs_disco_top #(
    parameter CLK_HZ = 50_000_000,
    parameter BAUD   = 115_200,
    parameter HALF   = 4
) (
    //bank 0 (1.8v lvcmos18)
    input  wire       clk_50m,
    input  wire       sw2_rst_n,     //u18 active-low reset pushbutton
    input  wire       sw1_fault_n,   //t19 active-low live tmr bist pushbutton
    input  wire       dip1_ext_spi,  //u17 active-low: on(0)=mikrobus spi, off(1)=ftdi uart
    input  wire       uart_rx,       //w21 ft4232h ch d -> fpga rx
    output wire       uart_tx,       //y21 fpga tx -> ft4232h ch d
    output wire [6:0] led,           //led1..led7 active-high (t18..u15)

    //bank 1 (3.3v lvcmos33) external spi on mikrobus j5
    input  wire       mbus_sck,      //e17
    input  wire       mbus_mosi,     //e11
    output wire       mbus_miso,     //a18
    input  wire       mbus_cs_n,     //c16

    //bank 1 (3.3v lvcmos33) pemu 18 user pins on raspberry pi 40-pin j10
    input  wire       pps,           //ui[3] / pin 18 -> j10-7  (e12)
    input  wire [3:0] pin_in,        //ui[7:4] / pins 0..3 -> j10-11,12,13,15
    output wire [5:0] pin_out,       //uo[7:2] / pins 4..9 -> j10-16,18,22,29,31,32
    inout  wire [7:0] pin_io         //uio[7:0] / pins 10..17 -> j10-3(sda),5(scl),33,35,36,37,38,40
);
    //power-on reset + debounced sw2 reset (active-low)
    reg [1:0]  rst_sync;
    reg [19:0] por;
    always @(posedge clk_50m) begin
        rst_sync <= {rst_sync[0], sw2_rst_n};
        if (!rst_sync[1])
            por <= 20'd0;
        else if (!por[19])
            por <= por + 20'd1;
    end
    wire rst_n = por[19];

    //heartbeat (~1.5 hz at 50 mhz)
    reg [24:0] hb;
    always @(posedge clk_50m or negedge rst_n)
        if (!rst_n) hb <= 25'd0;
        else        hb <= hb + 25'd1;

    //debounced sw1 falling-edge detector (~20 ms at 50 mhz)
    reg [1:0]  sw1_s;
    reg [19:0] sw1_cnt;
    reg        sw1_db, sw1_prev;
    wire       sw1_press = sw1_prev & ~sw1_db;
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            sw1_s    <= 2'b11;
            sw1_cnt  <= 20'd0;
            sw1_db   <= 1'b1;
            sw1_prev <= 1'b1;
        end else begin
            sw1_s    <= {sw1_s[0], sw1_fault_n};
            sw1_prev <= sw1_db;
            if (sw1_s[1] == sw1_db) begin
                sw1_cnt <= 20'd0;
            end else if (sw1_cnt == 20'hfffff) begin
                sw1_db  <= sw1_s[1];
                sw1_cnt <= 20'd0;
            end else begin
                sw1_cnt <= sw1_cnt + 20'd1;
            end
        end
    end

    //onboard uart-to-spi bridge (host/pemu.py over usb-c ft4232h ch d)
    wire br_sck, br_mosi, br_cs_n;
    wire [7:0] uo, uio_out, uio_oe;
    bridge #(
        .CLK_HZ (CLK_HZ),
        .BAUD   (BAUD),
        .HALF   (HALF)
    ) u_br (
        .clk   (clk_50m),
        .rst_n (rst_n),
        .rx    (uart_rx),
        .tx    (uart_tx),
        .sck   (br_sck),
        .mosi  (br_mosi),
        .cs_n  (br_cs_n),
        .miso  (uo[0])
    );

    //hardware sw1 [s0] bist spi frame generator: writes 0x2003 to 0x8018
    //(cmd=0x00 write, addr=0x8018, wdat=0x2003 -> tmr=1, fault_pin=1, inj=copy 1)
    //cycles through copy 0, 1, 2 (0x1003, 0x2003, 0x3003) on successive presses.
    reg        inj_pend, inj_busy;
    reg [1:0]  inj_copy;
    reg [39:0] inj_sh;
    reg [5:0]  inj_bits;
    reg [2:0]  inj_div;
    reg        inj_sck, inj_cs_n;
    wire       host_idle = dip1_ext_spi ? br_cs_n : mbus_cs_n;
    wire [15:0] inj_word = {2'b00, (inj_copy + 2'd1), 10'd0, 2'b11};

    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            inj_pend <= 1'b0;
            inj_busy <= 1'b0;
            inj_copy <= 2'd0;
            inj_sh   <= 40'd0;
            inj_bits <= 6'd0;
            inj_div  <= 3'd0;
            inj_sck  <= 1'b0;
            inj_cs_n <= 1'b1;
        end else begin
            if (sw1_press)
                inj_pend <= 1'b1;
            if (!inj_busy) begin
                inj_cs_n <= 1'b1;
                inj_sck  <= 1'b0;
                if (inj_pend && host_idle) begin
                    inj_pend <= 1'b0;
                    inj_busy <= 1'b1;
                    inj_cs_n <= 1'b0;
                    inj_sh   <= {8'h00, 16'h8018, inj_word};
                    inj_bits <= 6'd40;
                    inj_div  <= HALF - 1;
                    inj_copy <= (inj_copy == 2'd2) ? 2'd0 : (inj_copy + 2'd1);
                end
            end else if (inj_div != 3'd0) begin
                inj_div <= inj_div - 3'd1;
            end else begin
                inj_div <= HALF - 1;
                if (!inj_sck) begin
                    inj_sck <= 1'b1;
                end else begin
                    inj_sck <= 1'b0;
                    if (inj_bits == 6'd1) begin
                        inj_busy <= 1'b0;
                        inj_cs_n <= 1'b1;
                    end else begin
                        inj_sh   <= {inj_sh[38:0], 1'b0};
                        inj_bits <= inj_bits - 6'd1;
                    end
                end
            end
        end
    end

    //spi mux: sw1 bist injector takes priority when idle, else dip1 selects bridge vs mikrobus
    wire ext_mode = ~dip1_ext_spi;
    wire sck  = inj_busy ? inj_sck    : (ext_mode ? mbus_sck  : br_sck);
    wire mosi = inj_busy ? inj_sh[39] : (ext_mode ? mbus_mosi : br_mosi);
    wire cs_n = inj_busy ? inj_cs_n   : (ext_mode ? mbus_cs_n : br_cs_n);
    assign mbus_miso = uo[0];

    //unmodified tiny tapeout asic top
    tt_um_kfilipekk_pemu u_chip (
        .ui_in   ({pin_in, pps, cs_n, mosi, sck}),
        .uo_out  (uo),
        .uio_in  (pin_io),
        .uio_out (uio_out),
        .uio_oe  (uio_oe),
        .ena     (1'b1),
        .clk     (clk_50m),
        .rst_n   (rst_n)
    );

    assign pin_out = uo[7:2];
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : g_io
            assign pin_io[i] = uio_oe[i] ? uio_out[i] : 1'bz;
        end
    endgenerate

    //active-high user leds (npn-driven on mpfs-disco-kit, schematic sheet 8):
    //led[0]=led1 heartbeat, led[1]=led2 red tmr fault (uo[6]), led[2]=led3 irq (uo[1]),
    //led[3]=led4 spi cs active, led[4]=led5 dtc tx (uo[2]), led[5]=led6 pps, led[6]=led7 rst_n
    assign led = {rst_n, pps, uo[2], ~cs_n, uo[1], uo[6], hb[24]};
endmodule
