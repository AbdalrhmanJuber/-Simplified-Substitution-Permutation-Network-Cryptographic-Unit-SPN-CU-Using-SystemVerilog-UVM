
class spn_env extends uvm_env;
  
  //---------------------------------------
  // agent and scoreboard instances
  //---------------------------------------
  spn_agent      agent;
  spn_scoreboard scoreboard;
  
  `uvm_component_utils(spn_env)
  
  //---------------------------------------
  // constructor
  //---------------------------------------
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
  
  //---------------------------------------
  // build_phase
  //---------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    agent = spn_agent::type_id::create("agent", this);
    scoreboard = spn_scoreboard::type_id::create("scoreboard", this);
  endfunction : build_phase
  
  //---------------------------------------
  // connect_phase
  //---------------------------------------
  function void connect_phase(uvm_phase phase);
    // Connect monitor to scoreboard
    agent.monitor.item_collected_port.connect(scoreboard.item_collected_export);
  endfunction : connect_phase

endclass : spn_env