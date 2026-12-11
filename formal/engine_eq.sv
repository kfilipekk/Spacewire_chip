//one clock of the engine against engine_spec.vhdl from any state, any
//word, any inputs. the first state is free, so a depth 2 bmc covers every
//state: outputs are checked in both steps, the state after the clock in
//the second
module engine_eq (input clk, input [411:0] stim);
    wire inv_ok;
    wire [27:0] st_eq;
    wire [11:0] out_eq;

    engine_eq_core core (.clk(clk), .stim(stim), .inv_ok(inv_ok),
                         .st_eq(st_eq), .out_eq(out_eq));

    reg init = 1;
    always @(posedge clk) init <= 0;

    always @* begin
        //an invariant engine.sby proves from reset
        assume (inv_ok);
        out_mask: assert (out_eq[0]);
        out_val:  assert (out_eq[1]);
        dir_mask: assert (out_eq[2]);
        dir_val:  assert (out_eq[3]);
        irq_set:  assert (out_eq[4]);
        irq_clr:  assert (out_eq[5]);
        pc_out:   assert (out_eq[6]);
        tx_level: assert (out_eq[7]);
        rx_level: assert (out_eq[8]);
        rx_data:  assert (out_eq[9]);
        pc_dbg:   assert (out_eq[10]);
        f_dbg:    assert (out_eq[11]);
        if (!init) begin
            st_pc:       assert (st_eq[0]);
            st_x:        assert (st_eq[1]);
            st_y:        assert (st_eq[2]);
            st_isr:      assert (st_eq[3]);
            st_osr:      assert (st_eq[4]);
            st_isr_cnt:  assert (st_eq[5]);
            st_osr_cnt:  assert (st_eq[6]);
            st_t:        assert (st_eq[7]);
            st_to:       assert (st_eq[8]);
            st_to_cnt:   assert (st_eq[9]);
            st_f:        assert (st_eq[10]);
            st_delay:    assert (st_eq[11]);
            st_irq_wait: assert (st_eq[12]);
            st_nco:      assert (st_eq[13]);
            st_stsel:    assert (st_eq[14]);
            st_edge:     assert (st_eq[15]);
            st_st_val:   assert (st_eq[16]);
            st_st_ready: assert (st_eq[17]);
            st_adj:      assert (st_eq[18]);
            st_crc:      assert (st_eq[19]);
            st_run:      assert (st_eq[20]);
            st_last:     assert (st_eq[21]);
            st_line:     assert (st_eq[22]);
            st_tx_n:     assert (st_eq[23]);
            st_rx_n:     assert (st_eq[24]);
            st_tx:       assert (st_eq[25]);
            st_rx:       assert (st_eq[26]);
            st_ir:       assert (st_eq[27]);
        end
    end
endmodule
