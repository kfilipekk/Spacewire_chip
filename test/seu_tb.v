//the gate level upset campaign's bench: the netlist on its own, no dump
`default_nettype none
`timescale 1ns / 1ps

module tb ();
  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  reg [7:0] uio_in;
  reg scrub = 1'b0;
  reg save = 1'b0;
  reg load = 1'b0;
  reg slot = 1'b0;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;

  tt_um_kfilipekk_pemu user_project (
      .ui_in  (ui_in),
      .uo_out (uo_out),
      .uio_in (uio_in),
      .uio_out(uio_out),
      .uio_oe (uio_oe),
      .ena    (ena),
      .clk    (clk),
      .rst_n  (rst_n)
  );

endmodule
