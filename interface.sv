interface spn_if(input logic clk, reset);

  // Declaring DUT I/O signals
  logic [1:0]  opcode;
  logic [15:0] data_in;
  logic [31:0] skey;

  logic [15:0] data_out;
  logic [1:0]  valid;

  // Driver clocking block
  clocking driver_cb @(posedge clk);
    default input #1 output #1;
    output opcode;
    output data_in;
    output skey;
    input  data_out;
    input  valid;
  endclocking

  // Monitor clocking block
  clocking monitor_cb @(posedge clk);
    default input #1 output #1;
    input opcode;
    input data_in;
    input skey;
    input data_out;
    input valid;
  endclocking

  // Driver modport
  modport DRIVER (clocking driver_cb, input clk, reset);

  //---------------------------------------
  // Monitor modport
  //---------------------------------------
  modport MONITOR (clocking monitor_cb, input clk, reset);

endinterface