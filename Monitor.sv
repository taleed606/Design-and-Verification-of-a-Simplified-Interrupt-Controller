class Monitor extends uvm_monitor;

  `uvm_component_utils(Monitor)

  // Virtual interface
  virtual interrface vif;
  
  // Analysis port to send captured transactions to other components (scoreboard)
  uvm_analysis_port #(seq_item) item_collected_port;
  
  // Placeholder to hold the captured transaction before sending
  seq_item trans_collected;

  // Constructor
  function new (string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
 
  // Build phase: create analysis port and get virtual interface handle
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_collected_port = new("item_collected_port", this);
    if(!uvm_config_db#(virtual interrface)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", {"virtual interface must be set for: ", get_full_name(), ".vif"});
  endfunction: build_phase

  // Connect phase (empty here, but required for UVM compliance)
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction : connect_phase

  // Variables to track previous signal states and determine valid output events
  bit prev_irq_out = 0;
  bit valid_output;
  bit no_unmasked_irqs;
  
  // Run phase: continuously sample DUT signals and convert to transactions
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(posedge vif.MONITOR.clk);

      // Detect corner case: no unmasked IRQs active
      no_unmasked_irqs = ((vif.monitor_cb.IRQ & ~vif.monitor_cb.Mask) == 8'b0);

      // Default conditions to capture stable output transactions:
      //  - IRQ_OUT rising edge
      //  - ACK asserted
      valid_output = ((vif.monitor_cb.IRQ_OUT == 1) && (prev_irq_out == 0)) ||
                     (vif.monitor_cb.ACK == 1);

      // Capture transaction on corner case even if default triggers not met
      if (!valid_output && no_unmasked_irqs) begin
        valid_output = 1;
        `uvm_info(get_type_name(),
                  "********Corner case detected in monitor: No unmasked IRQs, capturing transaction",
                  UVM_LOW);
      end
      
      // Also capture during reset assertion if no other triggers are active
      if (!valid_output && (vif.Rstn == 0)) begin
        valid_output = 1;
        `uvm_info(get_type_name(),
                  "**** Reset asserted: capturing transaction with IRQ_OUT=0",
                  UVM_LOW);
      end
      
      // If valid output condition is met, create and send transaction
      if (valid_output) begin
        trans_collected = seq_item::type_id::create("trans_collected");
        trans_collected.IRQ     = vif.monitor_cb.IRQ;
        trans_collected.Mask    = vif.monitor_cb.Mask;
        trans_collected.ACK     = vif.monitor_cb.ACK;
        trans_collected.IRQ_OUT = vif.monitor_cb.IRQ_OUT;
        trans_collected.IRQ_ID  = vif.monitor_cb.IRQ_ID;

        `uvm_info(get_type_name(),
                  $sformatf("Sending stable output to scoreboard %s", trans_collected.sprint()),
                  UVM_NONE);
        item_collected_port.write(trans_collected);
      end

      // Update previous IRQ_OUT for edge detection next cycle
      prev_irq_out = vif.monitor_cb.IRQ_OUT;
    end
  endtask

endclass : Monitor
