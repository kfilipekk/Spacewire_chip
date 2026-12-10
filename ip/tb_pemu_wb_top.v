//full-core wishbone b4 testbench for pemu_wb_top
`timescale 1ns/1ps
`default_nettype none

module tb_pemu_wb_top;
    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [15:0] adr = 16'h0;
    reg  [15:0] dat_i = 16'h0;
    wire [15:0] dat_o;
    reg         we = 1'b0;
    reg         stb = 1'b0;
    reg         cyc = 1'b0;
    wire        ack;
    wire        irq;
    reg  [7:0]  ui_in = 8'h0;
    wire [7:0]  uo_out;
    reg  [7:0]  uio_in = 8'h0;
    wire [7:0]  uio_out;
    wire [7:0]  uio_oe;

    always #8.333 clk = ~clk;

    pemu_wb_top u_dut (
        .wb_clk_i(clk), .wb_rst_i(rst),
        .wb_adr_i(adr), .wb_dat_i(dat_i), .wb_dat_o(dat_o),
        .wb_we_i(we), .wb_stb_i(stb), .wb_cyc_i(cyc), .wb_ack_o(ack),
        .irq_o(irq),
        .ui_in(ui_in), .uo_out(uo_out),
        .uio_in(uio_in), .uio_out(uio_out), .uio_oe(uio_oe)
    );

    task wb_write(input [15:0] a, input [15:0] d);
        begin
            @(negedge clk);
            adr <= a; dat_i <= d; we <= 1'b1; stb <= 1'b1; cyc <= 1'b1;
            @(posedge clk);
            while (!ack) @(posedge clk);
            @(negedge clk);
            stb <= 1'b0; cyc <= 1'b0; we <= 1'b0;
            @(posedge clk);
        end
    endtask

    task wb_read(input [15:0] a, output [15:0] d);
        begin
            @(negedge clk);
            adr <= a; we <= 1'b0; stb <= 1'b1; cyc <= 1'b1;
            @(posedge clk);
            while (!ack) @(posedge clk);
            d = dat_o;
            @(negedge clk);
            stb <= 1'b0; cyc <= 1'b0;
            @(posedge clk);
        end
    endtask

    task check(input [15:0] got, input [15:0] want, input [8*32-1:0] msg);
        begin
            if (got !== want) begin
                $display("FAIL %0s: got %04x want %04x", msg, got, want);
                $fatal(1);
            end
        end
    endtask

    reg [15:0] v, lo, hi;
    integer i;

    initial begin
        repeat (6) @(posedge clk);
        rst <= 1'b0;
        repeat (4) @(posedge clk);

        //id and scratch
        wb_read(16'h8000, v);
        check(v, 16'hc10c, "id");
        wb_write(16'h8001, 16'hbeef);
        wb_read(16'h8001, v);
        check(v, 16'hbeef, "scratch");

        //write lock blocks program writes until unlocked
        wb_write(16'h0000, 16'h1234);
        wb_read(16'h0000, v);
        check(v, 16'h0000, "locked_prog");

        wb_write(16'h801b, 16'h00a5);
        wb_write(16'h801b, 16'h005a);
        wb_read(16'h8018, v);
        check(v & 16'h0100, 16'h0100, "lock_open");

        //load program: pull block; mov pins, osr; mov isr, !osr; push block
        wb_write(16'h0000, 16'h80a0);
        wb_write(16'h0001, 16'ha007);
        wb_write(16'h0002, 16'ha157);
        wb_write(16'h0003, 16'h8020);
        wb_read(16'h0000, v); check(v, 16'h80a0, "prog0");
        wb_read(16'h0001, v); check(v, 16'ha007, "prog1");
        wb_read(16'h0002, v); check(v, 16'ha157, "prog2");
        wb_read(16'h0003, v); check(v, 16'h8020, "prog3");

        //configure engine 0: out_base=4, out_count=6, wrap 0..3
        wb_write(16'h8101, 16'h1880);
        wb_write(16'h8104, 16'h0300);

        //push two tx words and start engine 0
        wb_write(16'h8108, 16'h562a);
        wb_write(16'h8109, 16'h1234);
        wb_write(16'h8108, 16'hbe15);
        wb_write(16'h8109, 16'hdead);
        wb_write(16'h8016, 16'h0001);

        repeat (25) @(posedge clk);

        //verify pins, irq, status and rx fifo pop semantics
        wb_read(16'h8010, v);
        check(v & 16'h03f0, 16'h0150, "pin_out");
        if (uo_out[7:3] !== 5'b01010) begin
            $display("FAIL uo_out[7:3]: got %05b want 01010", uo_out[7:3]);
            $fatal(1);
        end
        if (irq !== 1'b1) begin
            $display("FAIL irq high expected");
            $fatal(1);
        end
        wb_read(16'h810c, v);
        check((v >> 4) & 16'h0007, 16'h0002, "rx_lvl_2");

        wb_read(16'h810a, lo);
        wb_read(16'h810b, hi);
        check(lo, 16'ha9d5, "rx0_lo");
        check(hi, 16'hedcb, "rx0_hi");

        wb_read(16'h810c, v);
        check((v >> 4) & 16'h0007, 16'h0001, "rx_lvl_1");

        wb_read(16'h810a, lo);
        wb_read(16'h810b, hi);
        check(lo, 16'h41ea, "rx1_lo");
        check(hi, 16'h2152, "rx1_hi");

        wb_read(16'h810c, v);
        check((v >> 4) & 16'h0007, 16'h0000, "rx_lvl_0");
        if (irq !== 1'b0) begin
            $display("FAIL irq low expected");
            $fatal(1);
        end

        $display("tb_pemu_wb_top PASS");
        $finish;
    end
endmodule
