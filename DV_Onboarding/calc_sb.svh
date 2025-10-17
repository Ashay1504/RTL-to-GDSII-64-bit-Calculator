class calc_sb #(int DataSize, int AddrSize);

  int mem_a [2**AddrSize];
  int mem_b [2**AddrSize];
  mailbox #(calc_seq_item #(DataSize, AddrSize)) sb_box;
  
  function new(mailbox #(calc_seq_item #(DataSize, AddrSize)) sb_box);
    this.sb_box = sb_box;
  endfunction

  task main();
    calc_seq_item #(DataSize, AddrSize) trans;
    logic [DataSize*2-1:0] expected_sum;
    logic [DataSize-1:0] operand_a, operand_b;

    forever begin
      sb_box.get(trans);
      if (trans.initialize) begin
        if (!trans.loc_sel) // SRAM A
          mem_a[trans.curr_wr_addr] = trans.lower_data;
        else // SRAM B
          mem_b[trans.curr_wr_addr] = trans.lower_data;
      end
      else if (trans.rdn_wr) begin // Write operation from DUT
        operand_a = mem_a[trans.curr_wr_addr];
        operand_b = mem_b[trans.curr_wr_addr];

        expected_sum = operand_a + operand_b;
        // <<< ADD THIS ENTIRE BLOCK OF CODE >>>
$display("-------------------------------------------");
$display("[SB TRACE] Checking address 0x%0x", trans.curr_wr_addr);
$display("[SB TRACE]   Operand A (from SB memory) = 0x%0h", operand_a);
$display("[SB TRACE]   Operand B (from SB memory) = 0x%0h", operand_b);
$display("[SB TRACE]   Expected Sum (A + B)       = 0x%0h", expected_sum);
$display("[SB TRACE]   Actual DUT Result          = 0x%0h", trans.lower_data);
$display("-------------------------------------------");
// <<< END OF ADDED CODE >>>

        // Compare only the lower 32 bits of the result.
if (trans.lower_data == expected_sum[DataSize-1:0]) begin
  $display($stime, " SB: PASS! Addr 0x%0x. DUT's lower 32 bits (0x%0h) match expected (0x%0h).",
      trans.curr_wr_addr, trans.lower_data, expected_sum[DataSize-1:0]);
end else begin
  $error($stime, " SB: FAIL! Addr 0x%0x. DUT's lower 32 bits (0x%0h) did NOT match expected (0x%0h).",
      trans.curr_wr_addr, trans.lower_data, expected_sum[DataSize-1:0]);
      $finish;
end
      end
    end
  endtask

endclass : calc_sb