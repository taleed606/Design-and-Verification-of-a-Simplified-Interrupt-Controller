`include "seq_item.sv"
`include "Sequencer.sv"
`include "Sequences.sv"
`include "Driver.sv"
`include "Monitor.sv"
class Agent extends uvm_agent;

  // UVM components inside the agent
  Driver    driver;
  Sequencer sequencer;
  Monitor   monitor;

  `uvm_component_utils(Agent)

  // Constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // Build phase: create components conditionally based on agent activity
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (get_is_active() == UVM_ACTIVE) begin
      driver    = Driver::type_id::create("driver", this);
      sequencer = Sequencer::type_id::create("sequencer", this);
    end

    // Monitor is always created, active or passive
    monitor = Monitor::type_id::create("monitor", this);
  endfunction : build_phase

  // Connect phase: connect driver port to sequencer export if active
  function void connect_phase(uvm_phase phase);
    if (get_is_active() == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction : connect_phase
endclass : Agent
