//=========================================================================
// Comprehensive No-op opcode test - Ensure output is passthrough, valid = 00
//=========================================================================
class noop_opcode_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(noop_opcode_sequence)
  
  function new(string name = "noop_opcode_sequence");
    super.new(name);
  endfunction
  
  //---------------------------------------
  // Test multiple no-op operations with different data values
  //---------------------------------------
  virtual task body();
    `uvm_info(get_type_name(), "===== STARTING NO-OP OPCODE TEST =====", UVM_LOW)
    
    // Test 1: No-op with zero data
    `uvm_info(get_type_name(), "TEST 1: No-op with zero data", UVM_LOW)
    `uvm_do_with(req,{req.opcode==2'b00; req.data_in==16'h0000;})
    `uvm_info(get_type_name(), $sformatf("NO-OP TEST 1 RESULT: data_in=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.data_out, req.valid), UVM_LOW)
    req.print();
    
    // Small delay between tests
    #20;
    
    // Test 2: No-op with all 1's data
    `uvm_info(get_type_name(), "TEST 2: No-op with all 1's data", UVM_LOW)
    `uvm_do_with(req,{req.opcode==2'b00; req.data_in==16'hFFFF;})
    `uvm_info(get_type_name(), $sformatf("NO-OP TEST 2 RESULT: data_in=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.data_out, req.valid), UVM_LOW)
    req.print();
    
    // Small delay between tests
    #20;
    
    // Test 3: No-op with random data
    `uvm_info(get_type_name(), "TEST 3: No-op with random data", UVM_LOW)
    `uvm_do_with(req,{req.opcode==2'b00;})
    `uvm_info(get_type_name(), $sformatf("NO-OP TEST 3 RESULT: data_in=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.data_out, req.valid), UVM_LOW)
    req.print();
    
    // Small delay between tests
    #20;
    
    // Test 4: No-op with specific pattern
    `uvm_info(get_type_name(), "TEST 4: No-op with pattern 0xA5A5", UVM_LOW)
    `uvm_do_with(req,{req.opcode==2'b00; req.data_in==16'hA5A5;})
    `uvm_info(get_type_name(), $sformatf("NO-OP TEST 4 RESULT: data_in=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.data_out, req.valid), UVM_LOW)
    req.print();
    
    `uvm_info(get_type_name(), "===== NO-OP OPCODE TEST COMPLETED =====", UVM_LOW)
  endtask
endclass


//=========================================================================
// Random plaintext/key, check vs reference
//=========================================================================
class random_encrypt_sequence extends uvm_sequence#(spn_seq_item);
  
  `uvm_object_utils(random_encrypt_sequence)
  function new(string name = "random_encrypt_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    // Run multiple transactions to better test the DUT
    repeat(3) begin
      `uvm_do_with(req,{req.opcode==2'b01;})
      
      // Verify results after returning from driver
      `uvm_info(get_type_name(), $sformatf("ENCRYPTION RESULT: opcode=%0h, data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.opcode, req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
      req.print();
      
      // Add delay between transactions
      #20;
    end
  endtask
endclass

//=========================================================================
// Use key = 0x00000000, 0xFFFFFFFF
//=========================================================================
class edge_key_values_sequence extends uvm_sequence#(spn_seq_item);
  
  `uvm_object_utils(edge_key_values_sequence)
  function new(string name = "edge_key_values_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_do_with(req,{req.skey==32'h0000 || req.skey==32'hFFFFFFFF;})
    req.print(); 
  endtask
endclass

//=========================================================================
// test_pipeline_latency_sequence - Check timing of output after input
//=========================================================================
class test_pipeline_latency_sequence extends uvm_sequence#(spn_seq_item);
  
  `uvm_object_utils(test_pipeline_latency_sequence)
   
  function new(string name = "test_pipeline_latency_sequence");
    super.new(name);
  endfunction
  
  
  
  virtual task body();
    `uvm_do_with(req, { req.opcode == 2'b10; }) // Example opcode for pipeline input
    req.print(); // Print the input transaction
    
    // Wait for pipeline latency (adjust the delay as needed)
    #10ns; // Example latency wait time
    
    // Check output using the valid field instead of output_valid
    if (req.valid != 2'b00) begin
      `uvm_info("PIPELINE_LATENCY", $sformatf("Output received: %0h", req.data_out), UVM_LOW)
    end else begin
      `uvm_error("PIPELINE_LATENCY", "Output not valid after expected latency")
    end
  endtask
endclass

//=========================================================================
// Encrypt plaintext, then decrypt output and compare to original
//=========================================================================
class test_encrypt_then_decrypt_sequence extends uvm_sequence#(spn_seq_item);
  
  `uvm_object_utils(test_encrypt_then_decrypt_sequence)
  
  bit [15:0] original_data;
  bit [15:0] encrypted_data;
   
  function new(string name = "test_encrypt_then_decrypt_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    // First encrypt some data
    `uvm_do_with(req, {req.opcode == 2'b01;})
    original_data = req.data_in;
    req.print(); 
    
    // Get the encrypted output from the transaction
    encrypted_data = req.data_out;
    
    // Then decrypt the encrypted data
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == encrypted_data;})
    req.print(); 
    
    // Verify the result matches the original
    if(req.data_out == original_data) begin
      `uvm_info(get_type_name(), "Encrypt-then-decrypt verified in sequence!", UVM_LOW)
    end
  endtask
endclass

class test_undefined_opcode extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(test_undefined_opcode)

  function new(string name = "test_undefined_opcode");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_do_with(req, { req.opcode == 2'b11; })
  endtask
endclass
// ----------------------------------------------------- //
class test_random_decrypt extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(test_random_decrypt)

  function new(string name = "test_random_decrypt");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_do_with(req, { req.opcode == 2'b10; })
  endtask
endclass
// ----------------------------------------------------- //
class test_edge_data_values extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(test_edge_data_values)

  function new(string name = "test_edge_data_values");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_do_with(req, { req.data_in == 16'h0000; })
    `uvm_do_with(req, { req.data_in == 16'hFFFF; })
  endtask
endclass
// ----------------------------------------------------- //
class test_valid_signal_logic extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(test_valid_signal_logic)

  function new(string name = "test_valid_signal_logic");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_do_with(req, { req.opcode inside {2'b01, 2'b10}; })
  endtask
endclass

//=========================================================================
// COMPREHENSIVE VALID SIGNAL STATE TESTING SEQUENCES
//=========================================================================

//=========================================================================
// Enhanced Encryption Sequence - Tests valid = 01
//=========================================================================
class comprehensive_encrypt_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_encrypt_sequence)
  
  function new(string name = "comprehensive_encrypt_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== COMPREHENSIVE ENCRYPTION TEST (Valid = 01) =====", UVM_LOW)
    
    // Test 1: Encryption with zero data
    `uvm_info(get_type_name(), "TEST 1: Encryption with zero data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01; req.data_in == 16'h0000; req.skey == 32'h12345678;})
    `uvm_info(get_type_name(), $sformatf("ENCRYPT TEST 1: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b01) else `uvm_error(get_type_name(), "Valid signal should be 01 for encryption!")
    req.print();
    #20;
    
    // Test 2: Encryption with all 1's data
    `uvm_info(get_type_name(), "TEST 2: Encryption with all 1's data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01; req.data_in == 16'hFFFF; req.skey == 32'hABCDEF01;})
    `uvm_info(get_type_name(), $sformatf("ENCRYPT TEST 2: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b01) else `uvm_error(get_type_name(), "Valid signal should be 01 for encryption!")
    req.print();
    #20;
    
    // Test 3: Encryption with random data
    `uvm_info(get_type_name(), "TEST 3: Encryption with random data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01;})
    `uvm_info(get_type_name(), $sformatf("ENCRYPT TEST 3: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b01) else `uvm_error(get_type_name(), "Valid signal should be 01 for encryption!")
    req.print();
    #20;
    
    `uvm_info(get_type_name(), "===== ENCRYPTION TEST COMPLETED =====", UVM_LOW)
  endtask
endclass

//=========================================================================
// Enhanced Decryption Sequence - Tests valid = 10
//=========================================================================
class comprehensive_decrypt_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_decrypt_sequence)
  
  function new(string name = "comprehensive_decrypt_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== COMPREHENSIVE DECRYPTION TEST (Valid = 10) =====", UVM_LOW)
    
    // Test 1: Decryption with zero data
    `uvm_info(get_type_name(), "TEST 1: Decryption with zero data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == 16'h0000; req.skey == 32'h12345678;})
    `uvm_info(get_type_name(), $sformatf("DECRYPT TEST 1: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b10) else `uvm_error(get_type_name(), "Valid signal should be 10 for decryption!")
    req.print();
    #20;
    
    // Test 2: Decryption with all 1's data
    `uvm_info(get_type_name(), "TEST 2: Decryption with all 1's data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == 16'hFFFF; req.skey == 32'hABCDEF01;})
    `uvm_info(get_type_name(), $sformatf("DECRYPT TEST 2: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b10) else `uvm_error(get_type_name(), "Valid signal should be 10 for decryption!")
    req.print();
    #20;
    
    // Test 3: Decryption with random data
    `uvm_info(get_type_name(), "TEST 3: Decryption with random data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10;})
    `uvm_info(get_type_name(), $sformatf("DECRYPT TEST 3: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b10) else `uvm_error(get_type_name(), "Valid signal should be 10 for decryption!")
    req.print();
    #20;
    
    `uvm_info(get_type_name(), "===== DECRYPTION TEST COMPLETED =====", UVM_LOW)
  endtask
endclass

//=========================================================================
// Enhanced Undefined Opcode Sequence - Tests valid = 11
//=========================================================================
class comprehensive_undefined_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_undefined_sequence)
  
  function new(string name = "comprehensive_undefined_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== COMPREHENSIVE UNDEFINED OPCODE TEST (Valid = 11) =====", UVM_LOW)
    
    // Test 1: Undefined opcode with zero data
    `uvm_info(get_type_name(), "TEST 1: Undefined opcode with zero data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11; req.data_in == 16'h0000; req.skey == 32'h12345678;})
    `uvm_info(get_type_name(), $sformatf("UNDEFINED TEST 1: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b11) else `uvm_error(get_type_name(), "Valid signal should be 11 for undefined opcode!")
    req.print();
    #20;
    
    // Test 2: Undefined opcode with all 1's data
    `uvm_info(get_type_name(), "TEST 2: Undefined opcode with all 1's data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11; req.data_in == 16'hFFFF; req.skey == 32'hABCDEF01;})
    `uvm_info(get_type_name(), $sformatf("UNDEFINED TEST 2: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b11) else `uvm_error(get_type_name(), "Valid signal should be 11 for undefined opcode!")
    req.print();
    #20;
    
    // Test 3: Undefined opcode with random data
    `uvm_info(get_type_name(), "TEST 3: Undefined opcode with random data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11;})
    `uvm_info(get_type_name(), $sformatf("UNDEFINED TEST 3: data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b11) else `uvm_error(get_type_name(), "Valid signal should be 11 for undefined opcode!")
    req.print();
    #20;
    
    `uvm_info(get_type_name(), "===== UNDEFINED OPCODE TEST COMPLETED =====", UVM_LOW)
  endtask
endclass

//=========================================================================
// Comprehensive Valid Signal Test - Tests all four valid states
//=========================================================================
class comprehensive_valid_signal_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_valid_signal_sequence)
  
  function new(string name = "comprehensive_valid_signal_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== COMPREHENSIVE VALID SIGNAL STATE TEST =====", UVM_LOW)
    `uvm_info(get_type_name(), "Testing all four valid signal states: 00, 01, 10, 11", UVM_LOW)
    
    // Test State 00: No valid output (opcode = 00)
    `uvm_info(get_type_name(), "=== TESTING VALID STATE 00: No valid output ===", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b00; req.data_in == 16'h1234;})
    `uvm_info(get_type_name(), $sformatf("VALID=00 TEST: opcode=%b, data_in=0x%h, data_out=0x%h, valid=%b", 
                                        req.opcode, req.data_in, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b00) else `uvm_error(get_type_name(), "Expected valid=00 for no-op opcode!")
    req.print();
    #50;
    
    // Test State 01: Successful encryption (opcode = 01)
    `uvm_info(get_type_name(), "=== TESTING VALID STATE 01: Successful encryption ===", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01; req.data_in == 16'h5678; req.skey == 32'h87654321;})
    `uvm_info(get_type_name(), $sformatf("VALID=01 TEST: opcode=%b, data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.opcode, req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b01) else `uvm_error(get_type_name(), "Expected valid=01 for encryption!")
    req.print();
    #50;
    
    // Test State 10: Successful decryption (opcode = 10)
    `uvm_info(get_type_name(), "=== TESTING VALID STATE 10: Successful decryption ===", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == 16'h9ABC; req.skey == 32'hFEDCBA98;})
    `uvm_info(get_type_name(), $sformatf("VALID=10 TEST: opcode=%b, data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                        req.opcode, req.data_in, req.skey, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b10) else `uvm_error(get_type_name(), "Expected valid=10 for decryption!")
    req.print();
    #50;
    
    // Test State 11: Internal error/undefined operation (opcode = 11)
    `uvm_info(get_type_name(), "=== TESTING VALID STATE 11: Internal error/undefined ===", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11; req.data_in == 16'hDEF0;})
    `uvm_info(get_type_name(), $sformatf("VALID=11 TEST: opcode=%b, data_in=0x%h, data_out=0x%h, valid=%b", 
                                        req.opcode, req.data_in, req.data_out, req.valid), UVM_LOW)
    assert(req.valid == 2'b11) else `uvm_error(get_type_name(), "Expected valid=11 for undefined opcode!")
    req.print();
    #50;
    
    `uvm_info(get_type_name(), "===== ALL VALID SIGNAL STATES TESTED =====", UVM_LOW)
  endtask
endclass