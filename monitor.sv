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
    forever begin
      @(posedge vif.MONITOR.clk);
      
      // Create a new transaction object for each sampled transaction
      trans_collected = spn_seq_item::type_id::create("trans_collected");
      
      // Capture input signals
      trans_collected.data_in = vif.monitor_cb.data_in;
      trans_collected.skey = vif.monitor_cb.skey;
      // We don't have valid_in in seq_item, so skip it
      // trans_collected.valid_in = vif.monitor_cb.valid_in;
      trans_collected.opcode = vif.monitor_cb.opcode;
      
      // Print input values
      `uvm_info(get_type_name(), $sformatf("MONITOR INPUTS: data_in=0x%h, skey=0x%h, opcode=%b", 
                                        trans_collected.data_in, trans_collected.skey, 
                                        trans_collected.opcode), UVM_LOW)
    
       @(posedge vif.MONITOR.clk);
      
      // Capture output signals
      trans_collected.data_out = vif.monitor_cb.data_out;
      trans_collected.valid = vif.monitor_cb.valid; // Use valid instead of valid_out
      
      // Print output values
      `uvm_info(get_type_name(), $sformatf("MONITOR OUTPUTS: data_out=0x%h, valid=%b", 
                                         trans_collected.data_out, trans_collected.valid), UVM_LOW)
      
      // Send the transaction to subscribers (e.g., scoreboard)
      item_collected_port.write(trans_collected);
    end 
  endtask : run_phase

endclass : spn_monitor
