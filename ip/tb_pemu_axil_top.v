//full-core axi4-lite testbench for pemu_axil_top
`timescale 1ns/1ps
`default_nettype none

module tb_pemu_axil_top;
    reg         aclk = 1'b0;
    reg         aresetn = 1'b0;
    reg  [17:0] awaddr = 18'h0;
    reg         awvalid = 1'b0;
    wire        awready;
    reg  [31:0] wdata = 32'h0;
    reg  [3:0]  wstrb = 4'hf;
    reg         wvalid = 1'b0;
    wire        wready;
    wire [1:0]  bresp;
    wire        bvalid;
    reg         bready = 1'b0;
    reg  [17:0] araddr = 18'h0;
    reg         arvalid = 1'b0;
    wire        arready;
    wire [31:0] rdata;
    wire [1:0]  rresp;
    wire        rvalid;
    reg         rready = 1'b0;
    wire        irq;
    reg  [7:0]  ui_in = 8'h0;
    wire [7:0]  uo_out;
    reg  [7:0]  uio_in = 8'h0;
    wire [7:0]  uio_out;
    wire [7:0]  uio_oe;

    always #8.333 aclk = ~aclk;

    pemu_axil_top u_dut (
        .aclk(aclk), .aresetn(aresetn),
        .s_axi_awaddr(awaddr), .s_axi_awvalid(awvalid), .s_axi_awready(awready),
        .s_axi_wdata(wdata), .s_axi_wstrb(wstrb), .s_axi_wvalid(wvalid), .s_axi_wready(wready),
        .s_axi_bresp(bresp), .s_axi_bvalid(bvalid), .s_axi_bready(bready),
        .s_axi_araddr(araddr), .s_axi_arvalid(arvalid), .s_axi_arready(arready),
        .s_axi_rdata(rdata), .s_axi_rresp(rresp), .s_axi_rvalid(rvalid), .s_axi_rready(rready),
        .irq_o(irq),
        .ui_in(ui_in), .uo_out(uo_out),
        .uio_in(uio_in), .uio_out(uio_out), .uio_oe(uio_oe)
    );

    //simultaneous aw+w write
    task axil_write(input [15:0] a, input [15:0] d);
        reg aw_done, w_done;
        begin
            aw_done = 1'b0; w_done = 1'b0;
            @(negedge aclk);
            awaddr <= {a, 2'b00}; awvalid <= 1'b1;
            wdata  <= {16'h0, d}; wstrb <= 4'b0011; wvalid <= 1'b1;
            bready <= 1'b1;
            while (!aw_done || !w_done) begin
                @(posedge aclk);
                if (awvalid && awready) aw_done = 1'b1;
                if (wvalid && wready)   w_done  = 1'b1;
                @(negedge aclk);
                if (aw_done) awvalid <= 1'b0;
                if (w_done)  wvalid  <= 1'b0;
            end
            while (!bvalid) @(posedge aclk);
            if (bresp !== 2'b00) begin
                $display("FAIL bresp %b", bresp);
                $fatal(1);
            end
            @(negedge aclk);
            bready <= 1'b0;
        end
    endtask

    //split write: mode 0 = aw before w, mode 1 = w before aw, delayed bready
    task axil_write_split(input [15:0] a, input [15:0] d, input mode);
        begin
            @(negedge aclk);
            if (!mode) begin
                awaddr <= {a, 2'b00}; awvalid <= 1'b1;
                @(posedge aclk);
                while (!awready) @(posedge aclk);
                @(negedge aclk); awvalid <= 1'b0;
                repeat (2) @(posedge aclk);
                @(negedge aclk);
                wdata <= {16'h0, d}; wstrb <= 4'b0011; wvalid <= 1'b1;
                @(posedge aclk);
                while (!wready) @(posedge aclk);
                @(negedge aclk); wvalid <= 1'b0;
            end else begin
                wdata <= {16'h0, d}; wstrb <= 4'b0011; wvalid <= 1'b1;
                @(posedge aclk);
                while (!wready) @(posedge aclk);
                @(negedge aclk); wvalid <= 1'b0;
                repeat (2) @(posedge aclk);
                @(negedge aclk);
                awaddr <= {a, 2'b00}; awvalid <= 1'b1;
                @(posedge aclk);
                while (!awready) @(posedge aclk);
                @(negedge aclk); awvalid <= 1'b0;
            end
            while (!bvalid) @(posedge aclk);
            repeat (2) @(posedge aclk);
            @(negedge aclk); bready <= 1'b1;
            @(posedge aclk);
            @(negedge aclk); bready <= 1'b0;
        end
    endtask

    task axil_read(input [15:0] a, output [15:0] d, input integer delay_rready);
        begin
            @(negedge aclk);
            araddr <= {a, 2'b00}; arvalid <= 1'b1;
            @(posedge aclk);
            while (!arready) @(posedge aclk);
            @(negedge aclk);
            arvalid <= 1'b0;
            if (delay_rready == 0) rready <= 1'b1;
            @(posedge aclk);
            while (!rvalid) @(posedge aclk);
            if (delay_rready > 0) begin
                repeat (delay_rready) @(posedge aclk);
                @(negedge aclk);
                rready <= 1'b1;
                @(posedge aclk);
            end
            if (rresp !== 2'b00 || rdata[31:16] !== 16'h0000) begin
                $display("FAIL rresp/hi %b %04x", rresp, rdata[31:16]);
                $fatal(1);
            end
            d = rdata[15:0];
            @(negedge aclk);
            rready <= 1'b0;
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

    initial begin
        repeat (6) @(posedge aclk);
        aresetn <= 1'b1;
        repeat (4) @(posedge aclk);

        //id and scratch (including split aw/w orderings and rready backpressure)
        axil_read(16'h8000, v, 0);
        check(v, 16'hc10c, "id");
        axil_write_split(16'h8001, 16'hcafe, 1'b0);
        axil_read(16'h8001, v, 3);
        check(v, 16'hcafe, "scratch_aw_first");
        axil_write_split(16'h8001, 16'hbeef, 1'b1);
        axil_read(16'h8001, v, 0);
        check(v, 16'hbeef, "scratch_w_first");

        //write lock unlock
        axil_write(16'h0000, 16'h1234);
        axil_read(16'h0000, v, 0);
        check(v, 16'h0000, "locked_prog");

        axil_write(16'h801b, 16'h00a5);
        axil_write(16'h801b, 16'h005a);
        axil_read(16'h8018, v, 0);
        check(v & 16'h0100, 16'h0100, "lock_open");

        //load program and read back
        axil_write(16'h0000, 16'h80a0);
        axil_write(16'h0001, 16'ha007);
        axil_write(16'h0002, 16'ha157);
        axil_write(16'h0003, 16'h8020);
        axil_read(16'h0000, v, 0); check(v, 16'h80a0, "prog0");
        axil_read(16'h0001, v, 2); check(v, 16'ha007, "prog1");
        axil_read(16'h0002, v, 0); check(v, 16'ha157, "prog2");
        axil_read(16'h0003, v, 0); check(v, 16'h8020, "prog3");

        //configure engine 0: out_base=4, out_count=6, wrap 0..3
        axil_write(16'h8101, 16'h1880);
        axil_write(16'h8104, 16'h0300);

        //push two tx words and start engine 0
        axil_write(16'h8108, 16'h562a);
        axil_write(16'h8109, 16'h1234);
        axil_write(16'h8108, 16'hbe15);
        axil_write(16'h8109, 16'hdead);
        axil_write(16'h8016, 16'h0001);

        repeat (25) @(posedge aclk);

        //verify pins, irq, status and rx fifo pop with rready stall
        axil_read(16'h8010, v, 0);
        check(v & 16'h03f0, 16'h0150, "pin_out");
        if (uo_out[7:3] !== 5'b01010) begin
            $display("FAIL uo_out[7:3]: got %05b want 01010", uo_out[7:3]);
            $fatal(1);
        end
        if (irq !== 1'b1) begin
            $display("FAIL irq high expected");
            $fatal(1);
        end
        axil_read(16'h810c, v, 0);
        check((v >> 4) & 16'h0007, 16'h0002, "rx_lvl_2");

        //stall rready for 4 cycles on rx_lo read to prove single-pulse pop
        axil_read(16'h810a, lo, 4);
        axil_read(16'h810b, hi, 0);
        check(lo, 16'ha9d5, "rx0_lo");
        check(hi, 16'hedcb, "rx0_hi");

        axil_read(16'h810c, v, 0);
        check((v >> 4) & 16'h0007, 16'h0001, "rx_lvl_1");

        axil_read(16'h810a, lo, 0);
        axil_read(16'h810b, hi, 2);
        check(lo, 16'h41ea, "rx1_lo");
        check(hi, 16'h2152, "rx1_hi");

        axil_read(16'h810c, v, 0);
        check((v >> 4) & 16'h0007, 16'h0000, "rx_lvl_0");
        if (irq !== 1'b0) begin
            $display("FAIL irq low expected");
            $fatal(1);
        end

        $display("tb_pemu_axil_top PASS");
        $finish;
    end
endmodule
