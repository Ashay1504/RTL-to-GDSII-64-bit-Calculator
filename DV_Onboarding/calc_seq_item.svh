class calc_seq_item #(int DataSize, int AddrSize);

  rand logic rdn_wr;
  rand logic [AddrSize-1:0] read_start_addr;
  rand logic [AddrSize-1:0] read_end_addr;
  rand logic [AddrSize-1:0] write_start_addr;
  rand logic [AddrSize-1:0] write_end_addr;
  rand logic [DataSize-1:0] lower_data;
  rand logic [DataSize-1:0] upper_data;
  rand logic [AddrSize-1:0] curr_rd_addr;
  rand logic [AddrSize-1:0] curr_wr_addr;
  rand logic loc_sel;
  logic initialize;

  constraint read_end_gt_start {
    read_end_addr > read_start_addr;
  }
  // This constraint ensures the number of read operations matches the number of write operations.
constraint  write_end_gt_start {
  (write_end_addr - write_start_addr + 1)*2 == (read_end_addr - read_start_addr + 1);
}
  constraint address_ranges_valid {
    read_end_addr < (2**AddrSize);
    write_end_addr < (2**AddrSize);
  }

  // Constraints for coverage
  rand logic [AddrSize-1:0] calc_len;
  constraint calc_len_c {
    calc_len == read_end_addr - read_start_addr;
  }
  constraint c_short_calc {
    calc_len inside {[2:10]};
  }
  constraint c_long_calc {
    calc_len > (2**(AddrSize-1));
  }
  constraint c_low_addr {
    read_start_addr < 64;
    write_start_addr < 64;
  }
  constraint c_high_addr {
    read_start_addr > ((2**AddrSize) - 64);
  }

  function new();
    // By default, turn off specific constraints
    this.c_short_calc.constraint_mode(0);
    this.c_long_calc.constraint_mode(0);
    this.c_low_addr.constraint_mode(0);
    this.c_high_addr.constraint_mode(0);
  endfunction

endclass : calc_seq_item