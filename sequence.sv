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
// Enhanced Encryption Sequence - ONLY generates encryption stimulus
//=========================================================================
class comprehensive_encrypt_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_encrypt_sequence)
  
  function new(string name = "comprehensive_encrypt_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== GENERATING ENCRYPTION STIMULUS =====", UVM_LOW)
    
    // Test 1: Encryption with zero data
    `uvm_info(get_type_name(), "GENERATING: Encryption with zero data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01; req.data_in == 16'h0000; req.skey == 32'h12345678;})
    req.print();
    #20;
    
    // Test 2: Encryption with all 1's data
    `uvm_info(get_type_name(), "GENERATING: Encryption with all 1's data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01; req.data_in == 16'hFFFF; req.skey == 32'hABCDEF01;})
    req.print();
    #20;
    
    // Test 3: Encryption with random data
    `uvm_info(get_type_name(), "GENERATING: Encryption with random data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01;})
    req.print();
    #20;
    
    `uvm_info(get_type_name(), "===== ENCRYPTION STIMULUS COMPLETED =====", UVM_LOW)
  endtask
endclass

//=========================================================================
// Enhanced Decryption Sequence - ONLY generates decryption stimulus
//=========================================================================
class comprehensive_decrypt_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_decrypt_sequence)
  
  function new(string name = "comprehensive_decrypt_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== GENERATING DECRYPTION STIMULUS =====", UVM_LOW)
    
    // Test 1: Decryption with zero data
    `uvm_info(get_type_name(), "GENERATING: Decryption with zero data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == 16'h0000; req.skey == 32'h12345678;})
    req.print();
    #20;
    
    // Test 2: Decryption with all 1's data  
    `uvm_info(get_type_name(), "GENERATING: Decryption with all 1's data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == 16'hFFFF; req.skey == 32'hABCDEF01;})
    req.print();
    #20;
    
    // Test 3: Decryption with random data
    `uvm_info(get_type_name(), "GENERATING: Decryption with random data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10;})
    req.print();
    #20;
    
    `uvm_info(get_type_name(), "===== DECRYPTION STIMULUS COMPLETED =====", UVM_LOW)
  endtask
endclass

//=========================================================================
// Enhanced Undefined Opcode Sequence - ONLY generates undefined stimulus
//=========================================================================
class comprehensive_undefined_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_undefined_sequence)
  
  function new(string name = "comprehensive_undefined_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== GENERATING UNDEFINED OPCODE STIMULUS =====", UVM_LOW)
    
    // Test 1: Undefined opcode with zero data
    `uvm_info(get_type_name(), "GENERATING: Undefined opcode with zero data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11; req.data_in == 16'h0000; req.skey == 32'h12345678;})
    req.print();
    #20;
    
    // Test 2: Undefined opcode with all 1's data
    `uvm_info(get_type_name(), "GENERATING: Undefined opcode with all 1's data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11; req.data_in == 16'hFFFF; req.skey == 32'hABCDEF01;})
    req.print();
    #20;
    
    // Test 3: Undefined opcode with random data
    `uvm_info(get_type_name(), "GENERATING: Undefined opcode with random data", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11;})
    req.print();
    #20;
    
    `uvm_info(get_type_name(), "===== UNDEFINED OPCODE STIMULUS COMPLETED =====", UVM_LOW)
  endtask
endclass

//=========================================================================
// Comprehensive Valid Signal Test - ONLY generates stimulus for all opcodes
//=========================================================================
class comprehensive_valid_signal_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(comprehensive_valid_signal_sequence)
  
  function new(string name = "comprehensive_valid_signal_sequence");
    super.new(name);
  endfunction
  
  virtual task body();
    `uvm_info(get_type_name(), "===== GENERATING STIMULUS FOR ALL VALID SIGNAL STATES =====", UVM_LOW)
    `uvm_info(get_type_name(), "Generating stimulus for opcodes: 00, 01, 10, 11", UVM_LOW)
    
    // Generate stimulus for State 00: No valid output (opcode = 00)
    `uvm_info(get_type_name(), "GENERATING: No-op stimulus (should result in valid=00)", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b00; req.data_in == 16'h1234;})
    req.print();
    #50;
    
    // Generate stimulus for State 01: Successful encryption (opcode = 01)
    `uvm_info(get_type_name(), "GENERATING: Encryption stimulus (should result in valid=01)", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01; req.data_in == 16'h5678; req.skey == 32'h87654321;})
    req.print();
    #50;
    
    // Generate stimulus for State 10: Successful decryption (opcode = 10)
    `uvm_info(get_type_name(), "GENERATING: Decryption stimulus (should result in valid=10)", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == 16'h9ABC; req.skey == 32'hFEDCBA98;})
    req.print();
    #50;
    
    // Generate stimulus for State 11: Internal error/undefined operation (opcode = 11)
    `uvm_info(get_type_name(), "GENERATING: Undefined stimulus (should result in valid=11)", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b11; req.data_in == 16'hDEF0;})
    req.print();
    #50;
    
    `uvm_info(get_type_name(), "===== ALL VALID SIGNAL STATE STIMULUS GENERATED =====", UVM_LOW)
    `uvm_info(get_type_name(), "Scoreboard will verify the actual valid signal outputs", UVM_LOW)
  endtask
endclass

//=========================================================================
// Corrected Encrypt-Then-Decrypt Sequence - ONLY generates stimulus
//=========================================================================
class test_encrypt_then_decrypt_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(test_encrypt_then_decrypt_sequence)

  function new(string name = "test_encrypt_then_decrypt_sequence");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "===== GENERATING ENCRYPT-THEN-DECRYPT STIMULUS =====", UVM_LOW)
    
    // Step 1: Generate encryption stimulus
    `uvm_info(get_type_name(), "GENERATING: Encryption stimulus", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b01; req.data_in == 16'h940e; req.skey == 32'haf3d4ac3;})
    req.print();
    #50;
    
    // Step 2: Generate decryption stimulus with the known encrypted result
    // Note: We use the known encrypted result (0xa6f5) from our DUT analysis
    `uvm_info(get_type_name(), "GENERATING: Decryption stimulus (expecting round-trip to 0x940e)", UVM_LOW)
    `uvm_do_with(req, {req.opcode == 2'b10; req.data_in == 16'ha6f5; req.skey == 32'haf3d4ac3;})
    req.print();
    #50;
    
    `uvm_info(get_type_name(), "===== ENCRYPT-THEN-DECRYPT STIMULUS COMPLETED =====", UVM_LOW)
    `uvm_info(get_type_name(), "Scoreboard will verify the round-trip functionality", UVM_LOW)
  endtask
endclass

