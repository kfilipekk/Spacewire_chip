//mode b (commercial soc wrapper): exposes ip/pemu_axil_top as a standard
//32-bit axi4-lite slave for the polarfire soc mss fic_0 interconnect
//(0x6002_0000, 125 mhz fic_0_aclk or 50/60 mhz ccc clock, irq -> mss_int_f2m[16]
//= plic irq 134). drives pemu directly from linux via /dev/uio* + sdk/pemu_mmio.c
//with zero external mcu.
`default_nettype none

module mpfs_disco_axil_wrapper #(
    parameter ADDR_W = 18
) (
    input  wire              aclk,
    input  wire              aresetn,

    //axi4-lite slave interface (connect to fic0_initiator coreaxi4interconnect slave port)
    input  wire [ADDR_W-1:0] s_axi_awaddr,
    input  wire              s_axi_awvalid,
    output wire              s_axi_awready,
    input  wire [31:0]       s_axi_wdata,
    input  wire [3:0]        s_axi_wstrb,
    input  wire              s_axi_wvalid,
    output wire              s_axi_wready,
    output wire [1:0]        s_axi_bresp,
    output wire              s_axi_bvalid,
    input  wire              s_axi_bready,
    input  wire [ADDR_W-1:0] s_axi_araddr,
    input  wire              s_axi_arvalid,
    output wire              s_axi_arready,
    output wire [31:0]       s_axi_rdata,
    output wire [1:0]        s_axi_rresp,
    output wire              s_axi_rvalid,
    input  wire              s_axi_rready,

    //connect irq_o to mss_int_f2m[16] (plic irq 134)
    output wire              irq_o,

    //bank 0 status leds (optional)
    output wire [3:0]        status_led,

    //bank 1 3.3v pemu pins (same rpi j10 header mapping as mode a)
    input  wire              pps,
    input  wire [3:0]        pin_in,
    output wire [5:0]        pin_out,
    inout  wire [7:0]        pin_io
);
    wire [7:0] uo, uio_out, uio_oe;

    pemu_axil_top #(
        .ADDR_W (ADDR_W)
    ) u_pemu_axil (
        .aclk          (aclk),
        .aresetn       (aresetn),
        .s_axi_awaddr  (s_axi_awaddr),
        .s_axi_awvalid (s_axi_awvalid),
        .s_axi_awready (s_axi_awready),
        .s_axi_wdata   (s_axi_wdata),
        .s_axi_wstrb   (s_axi_wstrb),
        .s_axi_wvalid  (s_axi_wvalid),
        .s_axi_wready  (s_axi_wready),
        .s_axi_bresp   (s_axi_bresp),
        .s_axi_bvalid  (s_axi_bvalid),
        .s_axi_bready  (s_axi_bready),
        .s_axi_araddr  (s_axi_araddr),
        .s_axi_arvalid (s_axi_arvalid),
        .s_axi_arready (s_axi_arready),
        .s_axi_rdata   (s_axi_rdata),
        .s_axi_rresp   (s_axi_rresp),
        .s_axi_rvalid  (s_axi_rvalid),
        .s_axi_rready  (s_axi_rready),
        .irq_o         (irq_o),
        .ui_in         ({pin_in, pps, 3'b100}),
        .uo_out        (uo),
        .uio_in        (pin_io),
        .uio_out       (uio_out),
        .uio_oe        (uio_oe)
    );

    assign pin_out = uo[7:2];
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : g_io
            assign pin_io[i] = uio_oe[i] ? uio_out[i] : 1'bz;
        end
    endgenerate

    //active-high leds: [0]=aresetn, [1]=tmr fault (uo[6]), [2]=irq_o, [3]=dtc tx (uo[2])
    assign status_led = {uo[2], irq_o, uo[6], aresetn};
endmodule
