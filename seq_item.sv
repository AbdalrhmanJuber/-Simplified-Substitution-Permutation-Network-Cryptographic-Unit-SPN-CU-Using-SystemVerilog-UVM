
//-------------------------------------------------------------------------
//                        spn_seq_item - SPN-CU Sequence Item
//-------------------------------------------------------------------------

class spn_seq_item extends uvm_sequence_item;

  // Data and control fields
  rand bit [1:0]  opcode;
  rand bit [15:0] data_in;
  rand bit [31:0] skey;

  bit [15:0] data_out;
  bit [1:0]  valid;

  // Utility and Field Macros
  `uvm_object_utils_begin(spn_seq_item)
    `uvm_field_int(opcode,  UVM_ALL_ON)
    `uvm_field_int(data_in, UVM_ALL_ON)
    `uvm_field_int(skey,    UVM_ALL_ON)
  `uvm_object_utils_end

  // Constructor
  function new(string name = "spn_seq_item");
    super.new(name);
  endfunction

endclass