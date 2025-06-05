//=========================================================================
// Ensure output remains unchanged, valid = 00
//=========================================================================
class noop_opcode_sequence extends uvm_sequence#(spn_seq_item);
  `uvm_object_utils(noop_opcode_sequence)
  
  function new(string name = "noop_opcode_sequence");
    super.new(name);
  endfunction
  
  //---------------------------------------
  // Ensure output remains unchanged, valid = 00
  //---------------------------------------
  virtual task body();
    `uvm_do_with(req,{req.opcode==2'b00;}) 
    req.print();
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
    `uvm_do_with(req,{req.opcode==2'b01;})

    // Verify opcode after returning from driver
    `uvm_info(get_type_name(), $sformatf("After drive: opcode=%0h, data_in=%0h, data_out=%0h", 
                                       req.opcode, req.data_in, req.data_out), UVM_LOW)
    req.print();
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
    `uvm_do_with(req,{req.skey==32'h0000 || req.skey==32'hFFFF;})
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