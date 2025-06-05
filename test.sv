class spn_base_test extends uvm_test;

  `uvm_component_utils(spn_base_test)
  
  //---------------------------------------
  // env instance 
  //--------------------------------------- 
  spn_env env;

  //---------------------------------------
  // constructor
  //---------------------------------------
  function new(string name = "spn_base_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new

  //---------------------------------------
  // build_phase
  //---------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create the env
    env = spn_env::type_id::create("env", this);
  endfunction : build_phase
  
  //---------------------------------------
  // run_phase - starting the test
  //---------------------------------------
  virtual task run_phase(uvm_phase phase);
    // Base test doesn't do anything by default
    // Specific test classes will override this
  endtask : run_phase
  
  //---------------------------------------
  // end_of_elaboration phase
  //---------------------------------------  
  virtual function void end_of_elaboration();
    // Print's the topology
    print();
  endfunction

  //---------------------------------------
  // end_of_elobaration phase
  //---------------------------------------   
 function void report_phase(uvm_phase phase);
   uvm_report_server svr;
   super.report_phase(phase);
   
   svr = uvm_report_server::get_server();
   if(svr.get_severity_count(UVM_FATAL)+svr.get_severity_count(UVM_ERROR)>0) begin
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
     `uvm_info(get_type_name(), "----            TEST FAIL          ----", UVM_NONE)
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
    end
    else begin
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
     `uvm_info(get_type_name(), "----           TEST PASS           ----", UVM_NONE)
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
    end
  endfunction 

endclass : spn_base_test

//===============================================================
// Test Case: No-op opcode test
//===============================================================
class test_noop_opcode extends spn_base_test;
  `uvm_component_utils(test_noop_opcode)
  
  function new(string name = "test_noop_opcode", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    noop_opcode_sequence seq;
    phase.raise_objection(this);
    seq = noop_opcode_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_noop_opcode

//===============================================================
// Test Case: Random encryption test
//===============================================================
class test_random_encrypt extends spn_base_test;
  `uvm_component_utils(test_random_encrypt)
  
  function new(string name = "test_random_encrypt", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    random_encrypt_sequence seq;
    phase.raise_objection(this);
    seq = random_encrypt_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_random_encrypt

//===============================================================
// Test Case: Random decryption test
//===============================================================
class test_random_decrypt_test extends spn_base_test;
  `uvm_component_utils(test_random_decrypt_test)
  
  function new(string name = "test_random_decrypt_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    test_random_decrypt seq;
    phase.raise_objection(this);
    seq = test_random_decrypt::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_random_decrypt_test

//===============================================================
// Test Case: Edge key values test
//===============================================================
class test_edge_key_values extends spn_base_test;
  `uvm_component_utils(test_edge_key_values)
  
  function new(string name = "test_edge_key_values", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    edge_key_values_sequence seq;
    phase.raise_objection(this);
    seq = edge_key_values_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_edge_key_values

//===============================================================
// Test Case: Edge data values test
//===============================================================
class test_edge_data_values_test extends spn_base_test;
  `uvm_component_utils(test_edge_data_values_test)
  
  function new(string name = "test_edge_data_values_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    test_edge_data_values seq;
    phase.raise_objection(this);
    seq = test_edge_data_values::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_edge_data_values_test

//===============================================================
// Test Case: Undefined opcode test
//===============================================================
class test_undefined_opcode_test extends spn_base_test;
  `uvm_component_utils(test_undefined_opcode_test)
  
  function new(string name = "test_undefined_opcode_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    test_undefined_opcode seq;
    phase.raise_objection(this);
    seq = test_undefined_opcode::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_undefined_opcode_test

//===============================================================
// Test Case: Pipeline latency test
//===============================================================
class test_pipeline_latency_test extends spn_base_test;
  `uvm_component_utils(test_pipeline_latency_test)
  
  function new(string name = "test_pipeline_latency_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    test_pipeline_latency_sequence seq;
    phase.raise_objection(this);
    seq = test_pipeline_latency_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_pipeline_latency_test

//===============================================================
// Test Case: Valid signal logic test
//===============================================================
class test_valid_signal_logic_test extends spn_base_test;
  `uvm_component_utils(test_valid_signal_logic_test)
  
  function new(string name = "test_valid_signal_logic_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    test_valid_signal_logic seq;
    phase.raise_objection(this);
    seq = test_valid_signal_logic::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_valid_signal_logic_test

//===============================================================
// Test Case: Encrypt then decrypt test
//===============================================================
class test_encrypt_then_decrypt_test extends spn_base_test;
  `uvm_component_utils(test_encrypt_then_decrypt_test)
  
  function new(string name = "test_encrypt_then_decrypt_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    test_encrypt_then_decrypt_sequence seq;
    phase.raise_objection(this);
    seq = test_encrypt_then_decrypt_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_encrypt_then_decrypt_test
