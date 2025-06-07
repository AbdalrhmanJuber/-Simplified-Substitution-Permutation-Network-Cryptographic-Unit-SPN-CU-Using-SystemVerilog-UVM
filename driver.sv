`define DRIV_IF vif.DRIVER.driver_cb

class spn_driver extends uvm_driver #(spn_seq_item);


  virtual spn_if vif;
  `uvm_component_utils(spn_driver)

  function new (string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  //--------------------------------------- 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     if(!uvm_config_db#(virtual spn_if)::get(this, "", "vif", vif))
       `uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
       `uvm_info(get_type_name(), $sformatf("build_phase: %s", get_full_name()), UVM_MEDIUM);
  endfunction: build_phase


  virtual task run_phase(uvm_phase phase);
    forever begin
      seq_item_port.get_next_item(req);
      drive();
      seq_item_port.item_done();
    end
  endtask : run_phase

  
    virtual task drive();
    // First, ensure we start from idle state
    `DRIV_IF.opcode <= 0;
    `DRIV_IF.data_in <= 0;
    `DRIV_IF.skey <= 0;

    // Wait for clock edge to ensure clean state
    @(posedge vif.DRIVER.clk);
    
    // Now drive the actual test values
    `uvm_info(get_type_name(), $sformatf("DRIVING INPUTS: data_in=0x%h, skey=0x%h, opcode=%b", 
                                        req.data_in, req.skey, req.opcode), UVM_LOW)

    `DRIV_IF.data_in <= req.data_in;
    `DRIV_IF.skey <= req.skey;
    `DRIV_IF.opcode <= req.opcode;

    // Wait for DUT to process and respond
    @(posedge vif.DRIVER.clk);
    
    req.data_out = vif.DRIVER.driver_cb.data_out;
    req.valid = vif.DRIVER.driver_cb.valid;
    
    `uvm_info(get_type_name(), $sformatf("DUT RESPONSE: data_out=0x%h, valid=%b", 
                                        req.data_out, req.valid), UVM_LOW)
    
    `uvm_info(get_type_name(), "DRIVING COMPLETED", UVM_LOW)
  endtask : drive
endclass : spn_driver

