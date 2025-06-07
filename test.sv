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
// Test Case: Comprehensive No-op opcode test
//===============================================================
class test_noop_opcode extends spn_base_test;
  `uvm_component_utils(test_noop_opcode)
  
  function new(string name = "test_noop_opcode", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    noop_opcode_sequence seq;
    `uvm_info(get_type_name(), "TEST STARTING: test_noop_opcode", UVM_NONE)
    phase.raise_objection(this);
    
    // Create and start the no-op sequence
    seq = noop_opcode_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    
    // Wait for results to settle
    #100;
    
    `uvm_info(get_type_name(), "TEST COMPLETED: test_noop_opcode", UVM_NONE)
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
    `uvm_info(get_type_name(), "TEST STARTING: test_random_encrypt", UVM_NONE)
    phase.raise_objection(this);
    
    // Create and start sequence
    seq = random_encrypt_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    
    // Wait for results to settle
    #200;
    
    `uvm_info(get_type_name(), "TEST COMPLETED: test_random_encrypt", UVM_NONE)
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
    `uvm_info(get_type_name(), "TEST STARTING: test_edge_key_values", UVM_NONE)
    phase.raise_objection(this);
    seq = edge_key_values_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    #100; // Add some delay to see final outputs
    `uvm_info(get_type_name(), "TEST COMPLETED: test_edge_key_values", UVM_NONE)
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

//===============================================================
// COMPREHENSIVE VALID SIGNAL STATE TESTS
//===============================================================

//===============================================================
// Test Case: Comprehensive encryption test (Valid = 01)
//===============================================================
class test_comprehensive_encrypt extends spn_base_test;
  `uvm_component_utils(test_comprehensive_encrypt)
  
  function new(string name = "test_comprehensive_encrypt", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    comprehensive_encrypt_sequence seq;
    `uvm_info(get_type_name(), "TEST STARTING: Comprehensive Encryption (Valid=01)", UVM_NONE)
    phase.raise_objection(this);
    
    seq = comprehensive_encrypt_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    
    #100;
    `uvm_info(get_type_name(), "TEST COMPLETED: Comprehensive Encryption", UVM_NONE)
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_comprehensive_encrypt

//===============================================================
// Test Case: Comprehensive decryption test (Valid = 10)
//===============================================================
class test_comprehensive_decrypt extends spn_base_test;
  `uvm_component_utils(test_comprehensive_decrypt)
  
  function new(string name = "test_comprehensive_decrypt", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    comprehensive_decrypt_sequence seq;
    `uvm_info(get_type_name(), "TEST STARTING: Comprehensive Decryption (Valid=10)", UVM_NONE)
    phase.raise_objection(this);
    
    seq = comprehensive_decrypt_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    
    #100;
    `uvm_info(get_type_name(), "TEST COMPLETED: Comprehensive Decryption", UVM_NONE)
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_comprehensive_decrypt

//===============================================================
// Test Case: Comprehensive undefined opcode test (Valid = 11)
//===============================================================
class test_comprehensive_undefined extends spn_base_test;
  `uvm_component_utils(test_comprehensive_undefined)
  
  function new(string name = "test_comprehensive_undefined", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    comprehensive_undefined_sequence seq;
    `uvm_info(get_type_name(), "TEST STARTING: Comprehensive Undefined Opcode (Valid=11)", UVM_NONE)
    phase.raise_objection(this);
    
    seq = comprehensive_undefined_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    
    #100;
    `uvm_info(get_type_name(), "TEST COMPLETED: Comprehensive Undefined Opcode", UVM_NONE)
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_comprehensive_undefined

//===============================================================
// Test Case: Master test for all valid signal states
//===============================================================
class test_all_valid_signal_states extends spn_base_test;
  `uvm_component_utils(test_all_valid_signal_states)
  
  function new(string name = "test_all_valid_signal_states", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    comprehensive_valid_signal_sequence seq;
    `uvm_info(get_type_name(), "TEST STARTING: All Valid Signal States (00, 01, 10, 11)", UVM_NONE)
    phase.raise_objection(this);
    
    seq = comprehensive_valid_signal_sequence::type_id::create("seq");
    seq.start(env.agent.sequencer);
    
    #200;
    `uvm_info(get_type_name(), "TEST COMPLETED: All Valid Signal States", UVM_NONE)
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_all_valid_signal_states

//===============================================================
// Test Case: Sequential all-state testing
//===============================================================
class test_sequential_all_states extends spn_base_test;
  `uvm_component_utils(test_sequential_all_states)
  
  function new(string name = "test_sequential_all_states", uvm_component parent=null);
    super.new(name, parent);
  endfunction : new
  
  virtual task run_phase(uvm_phase phase);
    noop_opcode_sequence seq_noop;
    comprehensive_encrypt_sequence seq_encrypt;
    comprehensive_decrypt_sequence seq_decrypt;
    comprehensive_undefined_sequence seq_undefined;
    
    `uvm_info(get_type_name(), "TEST STARTING: Sequential All Valid States Testing", UVM_NONE)
    phase.raise_objection(this);
    
    // Test 1: No-op operations (Valid = 00)
    `uvm_info(get_type_name(), "=== PHASE 1: Testing Valid=00 (No-op) ===", UVM_NONE)
    seq_noop = noop_opcode_sequence::type_id::create("seq_noop");
    seq_noop.start(env.agent.sequencer);
    #100;
    
    // Test 2: Encryption operations (Valid = 01)
    `uvm_info(get_type_name(), "=== PHASE 2: Testing Valid=01 (Encryption) ===", UVM_NONE)
    seq_encrypt = comprehensive_encrypt_sequence::type_id::create("seq_encrypt");
    seq_encrypt.start(env.agent.sequencer);
    #100;
    
    // Test 3: Decryption operations (Valid = 10)
    `uvm_info(get_type_name(), "=== PHASE 3: Testing Valid=10 (Decryption) ===", UVM_NONE)
    seq_decrypt = comprehensive_decrypt_sequence::type_id::create("seq_decrypt");
    seq_decrypt.start(env.agent.sequencer);
    #100;
    
    // Test 4: Undefined operations (Valid = 11)
    `uvm_info(get_type_name(), "=== PHASE 4: Testing Valid=11 (Undefined) ===", UVM_NONE)
    seq_undefined = comprehensive_undefined_sequence::type_id::create("seq_undefined");
    seq_undefined.start(env.agent.sequencer);
    #100;
    
    `uvm_info(get_type_name(), "TEST COMPLETED: Sequential All Valid States Testing", UVM_NONE)
    phase.drop_objection(this);
  endtask : run_phase
endclass : test_sequential_all_states


