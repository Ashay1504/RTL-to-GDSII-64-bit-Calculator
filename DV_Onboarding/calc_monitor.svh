class calc_monitor #(int DataSize, int AddrSize);
  logic written = 0;
  virtual interface calc_if #(.DataSize(DataSize), .AddrSize(AddrSize)) calcVif;
  mailbox #(calc_seq_item #(DataSize, AddrSize)) mon_box;

  function new(virtual interface calc_if #(DataSize, AddrSize) calcVif);
    this.calcVif = calcVif;
    this.mon_box = new();
  endfunction

  task main();
    forever begin
      @(calcVif.cb);
      if (calcVif.cb.rd_en && calcVif.cb.wr_en) begin
        $error($stime, " Mon: Error! rd_en and wr_en both asserted.");
      end
      
      if (calcVif.cb.wr_en || calcVif.cb.rd_en) begin
        calc_seq_item #(DataSize, AddrSize) trans = new();
        trans.rdn_wr = calcVif.cb.wr_en;
        trans.curr_rd_addr = calcVif.cb.curr_rd_addr;
        trans.curr_wr_addr = calcVif.cb.curr_wr_addr;
        trans.loc_sel = calcVif.cb.loc_sel;

        if (trans.rdn_wr) begin // Write
          {trans.upper_data, trans.lower_data} = calcVif.cb.wr_data;
          if (!written) begin
            written = 1;
            mon_box.put(trans);
          end
        end
        else begin // Read
          @(calcVif.cb);
          written = 0;
          {trans.upper_data, trans.lower_data} = calcVif.cb.rd_data;
          mon_box.put(trans);
        end
      end

      if (calcVif.cb.initialize) begin
        calc_seq_item #(DataSize, AddrSize) trans = new();
        trans.initialize = 1;
        trans.curr_wr_addr = calcVif.cb.initialize_addr;
        trans.lower_data = calcVif.cb.initialize_data;
        trans.loc_sel = calcVif.cb.initialize_loc_sel;
        mon_box.put(trans);
      end
    end
  endtask : main

endclass : calc_monitor