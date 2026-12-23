#timing constraints for mpfs_disco_top (50 mhz onboard fabric oscillator x3 on r18)
create_clock -name {clk_50m} -period 20.000 [get_ports {clk_50m}]

#asynchronous external inputs (buttons, uart, spi, user pins, pps)
set_false_path -from [get_ports {sw2_rst_n sw1_fault_n dip1_ext_spi uart_rx mbus_sck mbus_mosi mbus_cs_n pps pin_in[*] pin_io[*]}]
set_false_path -to   [get_ports {uart_tx led[*] mbus_miso pin_out[*] pin_io[*]}]

#asynchronous tdc carry chains and gated ring oscillator: do not time-constrain tap propagation
set_false_path -through [get_nets -hierarchical {*u_line*carry*}]
set_false_path -through [get_nets -hierarchical {*u_line*tap_s*}]
set_false_path -through [get_nets -hierarchical {*u_ring*}]

#cal changes at most once per 16384 clocks (mirrors src/pemu.sdc)
set_multicycle_path -setup 2 -from [get_cells -hierarchical {*u_time*cal*}] -to [get_cells -hierarchical {*u_time*code1*}]
set_multicycle_path -hold  1 -from [get_cells -hierarchical {*u_time*cal*}] -to [get_cells -hierarchical {*u_time*code1*}]
