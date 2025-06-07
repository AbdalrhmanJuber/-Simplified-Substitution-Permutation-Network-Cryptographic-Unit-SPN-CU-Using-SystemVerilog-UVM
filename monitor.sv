class spn_monitor extends uvm_monitor;

  virtual spn_if vif;

  uvm_analysis_port #(spn_seq_item) item_collected_port;
  
  spn_seq_item trans_collected;

  `uvm_component_utils(spn_monitor)

  function new (string name, uvm_component parent);
    super.new(name, parent);
    trans_collected = new();
    item_collected_port = new("item_collected_port", this);
  endfunction : new


  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual spn_if)::get(this, "", "vif", vif))
       `uvm_fatal("NOVIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
  endfunction: build_phase
    //---------------------------------------
  // run_phase - convert the signal level activity to transaction level.
  // i.e, sample the values on interface signal ans assigns to transaction class fields
  //---------------------------------------
  virtual task run_phase(uvm_phase phase);
    bit transaction_detected = 0;
    
    forever begin
      // Wait for a valid transaction to start - look for any opcode change from idle
      @(posedge vif.MONITOR.clk);
      
      // Detect start of transaction - any opcode activity
      transaction_detected = 0;
      if(vif.monitor_cb.opcode != 0 || 
         (vif.monitor_cb.data_in != 0) || 
         (vif.monitor_cb.skey != 0)) begin
        transaction_detected = 1;
      end
      
      // Special case: if we see opcode=0 with data, it's a no-op test
      if(vif.monitor_cb.opcode == 0 && 
         (vif.monitor_cb.data_in != 0 || vif.monitor_cb.skey != 0)) begin
        transaction_detected = 1;
      end
      
      if(transaction_detected) begin
        // Create a new transaction object for each sampled transaction
        trans_collected = spn_seq_item::type_id::create("trans_collected");
        
        // Capture input signals
        trans_collected.data_in = vif.monitor_cb.data_in;
        trans_collected.skey = vif.monitor_cb.skey;
        trans_collected.opcode = vif.monitor_cb.opcode;
        
        // Print input values
        `uvm_info(get_type_name(), $sformatf("MONITOR INPUTS: data_in=0x%h, skey=0x%h, opcode=%b", 
                                          trans_collected.data_in, trans_collected.skey, 
                                          trans_collected.opcode), UVM_LOW)
        
        // Wait one clock for DUT to process
        @(posedge vif.MONITOR.clk);
        
        // For no-op (opcode=0), DUT responds immediately with valid=00
        // For other opcodes, wait for valid to become non-zero
        if(trans_collected.opcode == 2'b00) begin
          // No-op case: sample output immediately
          trans_collected.data_out = vif.monitor_cb.data_out;
          trans_collected.valid = vif.monitor_cb.valid;
        end else begin
          // Wait for DUT to process inputs and produce outputs (valid becomes non-zero)
          while(vif.monitor_cb.valid == 0) begin
            @(posedge vif.MONITOR.clk);
          end
          
          // Capture output signals
          trans_collected.data_out = vif.monitor_cb.data_out;
          trans_collected.valid = vif.monitor_cb.valid;
        end
        
        // Print output values
        `uvm_info(get_type_name(), $sformatf("MONITOR OUTPUTS: data_out=0x%h, valid=%b", 
                                           trans_collected.data_out, trans_collected.valid), UVM_LOW)
        
        // Send the transaction to subscribers (e.g., scoreboard)
        item_collected_port.write(trans_collected);
        
        // Wait for the transaction to complete (return to idle)
        while(vif.monitor_cb.opcode != 0 || vif.monitor_cb.data_in != 0 || vif.monitor_cb.skey != 0) begin
          @(posedge vif.MONITOR.clk);
        end
      end
    end 
  endtask : run_phase

endclass : spn_monitor