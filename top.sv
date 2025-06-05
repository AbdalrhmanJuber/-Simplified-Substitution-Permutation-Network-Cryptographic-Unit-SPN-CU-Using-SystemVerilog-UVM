module tbench_top;

  //---------------------------------------
  //clock and reset signal declaration
  //---------------------------------------
  bit clk;
  bit reset;
  
  //---------------------------------------
  //clock generation
  //---------------------------------------
  always #5 clk = ~clk;
  
  //---------------------------------------
  //reset Generation
  //---------------------------------------
  initial begin
    reset = 1;
    #5 reset = 0;
  end
  
  //---------------------------------------
  //interface instance
  //---------------------------------------
  spn_if intf(clk, reset);
  
  //---------------------------------------
  //DUT instance
  //---------------------------------------
  spn_cipher DUT (
    .clk(intf.clk),
    .rst(intf.reset),
    .data_in(intf.data_in),
    .skey(intf.skey),
    .opcode(intf.opcode),
    .data_out(intf.data_out),
    .valid(intf.valid)  // Changed from .valid_out to .valid to match module definition
  );
  
  //---------------------------------------
  //passing the interface handle to lower heirarchy using set method 
  //and enabling the wave dump
  //---------------------------------------
  initial begin 
    uvm_config_db#(virtual spn_if)::set(uvm_root::get(), "*", "vif", intf);
    //enable wave dump
    $dumpfile("dump.vcd");
    $dumpvars;
  end
  
  //---------------------------------------
  //calling test
  //---------------------------------------
  initial begin
    // Make sure to run test classes, not sequence classes
    run_test("test_edge_key_values");  // This is the correct test class name
    
    // The following line would cause the error you're seeing:
    // run_test("edge_key_values_sequence");  // This is a sequence, not a test
  end

endmodule
