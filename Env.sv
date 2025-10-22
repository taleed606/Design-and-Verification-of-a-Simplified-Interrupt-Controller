`include "Agent.sv"
`include "Scoreboard.sv"
class Env extends uvm_env;
  // agent and scoreboard instance
  Agent      agnt;
  Scoreboard scb;
  
  `uvm_component_utils(Env)
  
  // constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // build_phase - crate the components
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    agnt = Agent::type_id::create("agnt", this);
    scb  = Scoreboard::type_id::create("scb", this);
  endfunction : build_phase
  
  // connect_phase - connecting monitor and scoreboard port
  function void connect_phase(uvm_phase phase);
    agnt.monitor.item_collected_port.connect(scb.item_collected_export);
  endfunction : connect_phase

endclass : Env