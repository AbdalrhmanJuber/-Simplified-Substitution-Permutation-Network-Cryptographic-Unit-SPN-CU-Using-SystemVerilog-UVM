class spn_scoreboard extends uvm_scoreboard;

  spn_seq_item pkt_qu[$];

  spn_cipher_ref_model ref_model;

  uvm_analysis_imp#(spn_seq_item, spn_scoreboard) item_collected_export;
  `uvm_component_utils(spn_scoreboard)

  function new (string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
      item_collected_export = new("item_collected_export", this);
      ref_model = spn_cipher_ref_model::type_id::create("ref_model", this);
  endfunction: build_phase
  

  virtual function void write(spn_seq_item pkt);
    // Print transaction details when received in scoreboard
    `uvm_info(get_type_name(), $sformatf("SCOREBOARD RECEIVED: opcode=%b, data_in=0x%h, skey=0x%h, data_out=0x%h, valid=%b", 
                                       pkt.opcode, pkt.data_in, pkt.skey, pkt.data_out, pkt.valid), UVM_LOW)
    pkt.print();
    pkt_qu.push_back(pkt);
  endfunction : write

  // Add tracking variables for specific tests
  bit [15:0] encrypted_data;
  bit encrypt_phase_done = 0;
  bit [15:0] decrypt_input;
  bit [15:0] original_plaintext;
  

  virtual task run_phase(uvm_phase phase);
    spn_seq_item spn_pkt;
    bit [15:0] expected_data;
    bit [1:0] expected_valid;
    
    forever begin
      wait(pkt_qu.size() > 0);
      
      spn_pkt = pkt_qu.pop_front();
  
      // Special handling for encrypt-then-decrypt test
      if(spn_pkt.opcode == 2'b01 && !encrypt_phase_done) begin
        // Save the original input and the encrypted output
        original_plaintext = spn_pkt.data_in;
        encrypted_data = spn_pkt.data_out;
        encrypt_phase_done = 1;
      end
      else if(spn_pkt.opcode == 2'b10 && encrypt_phase_done) begin
        // For a proper test, the input to decrypt should be the encrypted output
        decrypt_input = spn_pkt.data_in;
        
        if(decrypt_input == encrypted_data) begin
          // Check if decrypt input matches the previous encrypt output
          `uvm_info(get_type_name(), "Proper encrypt-then-decrypt chain detected", UVM_LOW)
          
          // Now check if decrypt output matches original plaintext
          if(spn_pkt.data_out === original_plaintext) begin
            `uvm_info(get_type_name(), "PASS: Encrypt-then-decrypt test succeeded!", UVM_LOW)
          end 
          else begin
            `uvm_error(get_type_name(), 
                      $sformatf("Encrypt-then-decrypt failed! Original: 0x%4h, Result: 0x%4h", 
                      original_plaintext, spn_pkt.data_out))
          end
        end else begin
          `uvm_warning(get_type_name(), 
                    $sformatf("Encrypt-decrypt sequence detected but input mismatch! Encrypt output: 0x%4h, Decrypt input: 0x%4h", 
                    encrypted_data, decrypt_input))
                    `uvm_error(get_type_name(), 
                      $sformatf("Encrypt-then-decrypt failed! Original: 0x%4h, Result: 0x%4h", 
                      original_plaintext, spn_pkt.data_out))

        end // Added missing end
        encrypt_phase_done = 0;
      end      // Use reference model to compute expected output
      case(spn_pkt.opcode)
        2'b00: begin  // No-op (passthrough)
          expected_data = spn_pkt.data_in;  // Data should pass through unchanged
          expected_valid = 2'b00;    // Not valid output
        end
        2'b01: begin  // Encrypt
          expected_data = ref_model.encrypt(spn_pkt.data_in, spn_pkt.skey);
          expected_valid = 2'b01;
        end
        2'b10: begin  // Decrypt
          expected_data = ref_model.decrypt(spn_pkt.data_in, spn_pkt.skey);
          expected_valid = 2'b10;
        end
        2'b11: begin  // Undefined
          expected_valid = 2'b11;    // Error condition
          expected_data = 16'hXXXX;  // Don't care for undefined
        end
      endcase


        // Compare expected vs actual output - more detailed output
      `uvm_info(get_type_name(), $sformatf("COMPARISON - Valid: expected=%b, actual=%b", 
                                         expected_valid, spn_pkt.valid), UVM_LOW)
      `uvm_info(get_type_name(), $sformatf("COMPARISON - Data: expected=0x%h, actual=0x%h", 
                                         expected_data, spn_pkt.data_out), UVM_LOW)
                                         

       if(spn_pkt.valid !== expected_valid) begin
        `uvm_error(get_type_name(), 
                  $sformatf("Valid signal mismatch! Expected: %b, Got: %b", 
                  expected_valid, spn_pkt.valid)) // Use valid instead of valid_out
      end
      
      // Check data output for all cases except undefined opcode
      if(spn_pkt.opcode != 2'b11) begin
        if(spn_pkt.data_out !== expected_data) begin
          `uvm_error(get_type_name(), 
                    $sformatf("Data mismatch! Opcode: %b, Expected: 0x%4h, Got: 0x%4h", 
                    spn_pkt.opcode, expected_data, spn_pkt.data_out))
        end else begin
          `uvm_info(get_type_name(), 
                   $sformatf("PASS! Opcode: %b, Expected data: 0x%4h, Got: 0x%4h", 
                   spn_pkt.opcode, expected_data, spn_pkt.data_out), UVM_LOW)
        end
      end else begin
        // For undefined opcode, just report what we got
        `uvm_info(get_type_name(), 
                 $sformatf("Undefined opcode result: data_out=0x%4h, valid=%b", 
                 spn_pkt.data_out, spn_pkt.valid), UVM_LOW)
      end
    end
  endtask : run_phase
  
endclass : spn_scoreboard
