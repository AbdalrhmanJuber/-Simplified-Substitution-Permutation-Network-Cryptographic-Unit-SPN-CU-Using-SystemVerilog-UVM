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
    `DRIV_IF.opcode <= 0;

    @(posedge vif.DRIVER.clk);
    
    // Print input values before driving them
    `uvm_info(get_type_name(), $sformatf("DRIVING INPUTS: data_in=0x%h, skey=0x%h, opcode=%b", 
                                        req.data_in, req.skey, req.opcode), UVM_LOW)

    `DRIV_IF.data_in <= req.data_in;
    `DRIV_IF.skey <= req.skey;
    `DRIV_IF.opcode <= req.opcode;

    @(posedge vif.DRIVER.clk);
    
    // Print message after driving is complete
    `uvm_info(get_type_name(), "DRIVING COMPLETED", UVM_LOW)
  endtask : drive
endclass : spn_driver

