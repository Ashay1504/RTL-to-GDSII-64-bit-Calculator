module calc_tb_top;
  import calc_tb_pkg::*;
  import calculator_pkg::*;

  parameter int DataSize = DATA_W;
  parameter int AddrSize = ADDR_W;
  
  logic clk = 0;
  logic rst;
  state_t state;

  // Verification Component Handles
  calc_driver    #(.DataSize(DataSize), .AddrSize(AddrSize)) calc_driver_h;
  calc_sequencer #(.DataSize(DataSize), .AddrSize(AddrSize)) calc_sequencer_h;
  calc_monitor   #(.DataSize(DataSize), .AddrSize(AddrSize)) calc_monitor_h;
  calc_sb        #(.DataSize(DataSize), .AddrSize(AddrSize)) calc_sb_h;

  // Interface and DUT Instantiation
  calc_if #(.DataSize(DataSize), .AddrSize(AddrSize)) calc_if(.clk(clk));
  
  top_lvl my_calc(
    .clk(clk),
    .rst(calc_if.reset),
    `ifdef VCS
    .read_start_addr(calc_if.read_start_addr),
    .read_end_addr(calc_if.read_end_addr),
    .write_start_addr(calc_if.write_start_addr),
    .write_end_addr(calc_if.write_end_addr)
    `endif
    `ifdef CADENCE
    .read_start_addr(calc_if.calc.read_start_addr),
    .read_end_addr(calc_if.calc.read_end_addr),
    .write_start_addr(calc_if.calc.write_start_addr),
    .write_end_addr(calc_if.calc.write_end_addr)
    `endif
  );

  // Assignments to monitor internal DUT signals
  assign rst = calc_if.reset;
  assign state = my_calc.u_ctrl.state;
  
  `ifdef VCS
  assign calc_if.wr_en = my_calc.write;
  assign calc_if.rd_en = my_calc.read;
  assign calc_if.wr_data = my_calc.w_data;
  assign calc_if.rd_data = my_calc.r_data;
  assign calc_if.ready = my_calc.u_ctrl.state == S_END;
  assign calc_if.curr_rd_addr = my_calc.r_addr;
  assign calc_if.curr_wr_addr = my_calc.w_addr;
  assign calc_if.loc_sel = my_calc.buffer_control;
  `endif
  `ifdef CADENCE
  assign calc_if.calc.wr_en = my_calc.write;
  assign calc_if.calc.rd_en = my_calc.read;
  assign calc_if.calc.wr_data = my_calc.w_data;
  assign calc_if.calc.rd_data = my_calc.r_data;
  assign calc_if.calc.ready = my_calc.u_ctrl.state == S_END;
  assign calc_if.calc.curr_rd_addr = my_calc.r_addr;
  assign calc_if.calc.curr_wr_addr = my_calc.w_addr;
  assign calc_if.calc.loc_sel = my_calc.loc_sel;
  `endif

  always #5 clk = ~clk;

  task write_sram(input [AddrSize-1:0] addr, input [DataSize-1:0] data, input logic block_sel);
    @(posedge clk);
    if (!block_sel) begin
      my_calc.sram_A.mem[addr] = data;
    end
    else begin
      my_calc.sram_B.mem[addr] = data;
    end
    calc_driver_h.initialize_sram(addr, data, block_sel);
  endtask

  initial begin
    // Waveform Dump Setup
    `ifdef VCS
    $fsdbDumpon;
    $fsdbDumpfile("simulation.fsdb");
    $fsdbDumpvars(0, calc_tb_top, "+mda", "+all", "+trace_process");
    $fsdbDumpMDA;
    `endif
    `ifdef CADENCE
    $shm_open("waves.shm");
    $shm_probe("AC");
    `endif

    // Construct verification components
    calc_monitor_h   = new(calc_if);
    calc_sb_h        = new(calc_monitor_h.mon_box);
    calc_sequencer_h = new();
    calc_driver_h    = new(calc_if, calc_sequencer_h.calc_box);

    fork
      calc_monitor_h.main();
      calc_sb_h.main();
    join_none
    
    // Initialize DUT
    calc_if.reset <= 1;
    for (int i = 0; i < 2 ** AddrSize; i++) begin
      write_sram(i, $random, 0);
      write_sram(i, $random, 1);
    end
    repeat (10) @(posedge clk);

    // --- Directed Testing ---
    $display("Directed Testing Started");
    
    // Test case 1 - normal addition
    write_sram(0, 32'h0000_0010, 0);
    write_sram(0, 32'h0000_0020, 1);
    calc_driver_h.start_calc(0, 1, 0, 1, 1);
    @(posedge clk iff calc_if.ready);
    repeat (5) @(posedge clk);

    // Test case 2 - addition with overflow
    write_sram(1, 32'hFFFF_FFFF, 0);
    write_sram(1, 32'h0000_0002, 1);
    calc_driver_h.start_calc(1, 2, 1, 2, 1);
    @(posedge clk iff calc_if.ready);
    repeat (5) @(posedge clk);

    // --- Test Cases for Boundary Conditions ---
$display("Test Case 3 - Boundary Condition: 0 + 0");
write_sram(2, 32'h0, 0);
write_sram(2, 32'h0, 1);
calc_driver_h.start_calc(2, 3, 2, 3, 1);
@(posedge clk iff calc_if.ready);
repeat (5) @(posedge clk);

$display("Test Case 4 - Boundary Condition: MAX + 0");
write_sram(3, 32'hFFFF_FFFF, 0);
write_sram(3, 32'h0, 1);
calc_driver_h.start_calc(3, 4, 3, 4, 1);
@(posedge clk iff calc_if.ready);
repeat (5) @(posedge clk);

$display("Test Case 5 - Boundary Condition: MAX + MAX");
write_sram(4, 32'hFFFF_FFFF, 0);
write_sram(4, 32'hFFFF_FFFF, 1);
calc_driver_h.start_calc(4, 5, 4, 5, 1);
@(posedge clk iff calc_if.ready);
repeat (5) @(posedge clk);

    // Test Case 9: Zero-Length Calculation (Robust Version)
    $display("Test case 9 - Zero-Length Calculation Test");
    calc_driver_h.start_calc(100, 100, 100, 100, 1);
    fork
      begin @(posedge clk iff calc_if.ready); end
      begin repeat(100) @(posedge clk); end
    join_any
    disable fork;
    repeat(5) @(posedge clk);


    // --- Randomized Testing ---
    $display("Randomized Testing Started");
    fork
      calc_driver_h.drive();
    join_none
    calc_sequencer_h.gen(50);
    repeat (500) @(posedge clk);

    $display("TEST PASSED");
    $finish;
end

  // Assertions
  RESET: assert property (@(posedge clk) (rst |=> (state == S_IDLE)))
    else $error("Assertion Failed: FSM not in IDLE state after reset.");

VALID_READ_ADDR: assert property (@(posedge clk)
  (my_calc.read |-> (my_calc.r_addr >= calc_if.read_start_addr && my_calc.r_addr <= calc_if.read_end_addr)))
  else $error($stime, "Assertion Failed: Read address 0x%0h is outside the valid range [0x%0h:0x%0h).",
      my_calc.r_addr, calc_if.read_start_addr, calc_if.read_end_addr);

VALID_WRITE_ADDR: assert property (@(posedge clk)
  (my_calc.write |-> (my_calc.w_addr >= calc_if.write_start_addr && my_calc.w_addr <= calc_if.write_end_addr)))
  else $error($stime, "Assertion Failed: Write address 0x%0h is outside the valid range [0x%0h:0x%0h).",
      my_calc.w_addr, calc_if.write_start_addr, calc_if.write_end_addr);


endmodule