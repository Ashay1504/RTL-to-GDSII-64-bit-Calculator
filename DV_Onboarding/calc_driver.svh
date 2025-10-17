class calc_driver #(int DataSize, int AddrSize);

  mailbox #(calc_seq_item #(DataSize, AddrSize)) drv_box;
  virtual interface calc_if #(.DataSize(DataSize), .AddrSize(AddrSize)) calcVif;

  function new(virtual interface calc_if #(DataSize, AddrSize) calcVif,
      mailbox #(calc_seq_item #(DataSize, AddrSize)) drv_box);
    this.calcVif = calcVif;
    this.drv_box = drv_box;
  endfunction

  task reset_task();
    calcVif.cb.reset <= 1;
    repeat (5) @(calcVif.cb);
    calcVif.cb.reset <= 0;
    $display($stime, " DRV: Reset sequence applied.");
  endtask

  virtual task initialize_sram(input [AddrSize-1:0] addr, input [DataSize-1:0] data, input logic block_sel);
    @(calcVif.cb);
    calcVif.cb.initialize <= 1;
    calcVif.cb.initialize_addr <= addr;
    calcVif.cb.initialize_data <= data;
    calcVif.cb.initialize_loc_sel <= block_sel;
    @(calcVif.cb);
    calcVif.cb.initialize <= 0;
    $display($stime, " DRV: Initializing SRAM %s, Addr: 0x%0x, Data: 0x%0x", block_sel ? "B" : "A", addr, data);
  endtask : initialize_sram

  virtual task start_calc(input logic [AddrSize-1:0] read_start_addr, input logic [AddrSize-1:0] read_end_addr,
      input logic [AddrSize-1:0] write_start_addr, input logic [AddrSize-1:0] write_end_addr,
      input bit direct = 1);
    
    int delay;
    calc_seq_item #(DataSize, AddrSize) trans;

    $display($stime, " DRV: Starting calculation. Read Addr [0x%0x:0x%0x], Write Addr [0x%0x:0x%0x]",
        read_start_addr, read_end_addr, write_start_addr, write_end_addr);
    
    calcVif.cb.read_start_addr <= read_start_addr;
    calcVif.cb.read_end_addr <= read_end_addr;
    calcVif.cb.write_start_addr <= write_start_addr;
    calcVif.cb.write_end_addr <= write_end_addr;

    // Wait one clock cycle for addresses to stabilize before reset
    @(calcVif.cb); 

    reset_task();

    if (!direct) begin // Random Mode
      if (drv_box.try_peek(trans)) begin
        delay = $urandom_range(0, 5);
        repeat (delay) @(calcVif.cb);
      end
    end
  endtask : start_calc

  virtual task drive();
    calc_seq_item #(DataSize, AddrSize) trans;
    while (drv_box.try_get(trans)) begin
      start_calc(trans.read_start_addr, trans.read_end_addr, trans.write_start_addr, trans.write_end_addr, 0);
    end
  endtask : drive

endclass : calc_driver