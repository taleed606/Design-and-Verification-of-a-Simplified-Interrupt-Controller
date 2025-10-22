class Driver extends uvm_driver #(seq_item);
  
  // Internal variables
  int irq_id;
  bit no_unmasked_irqs;
  
  // Virtual interface handle
  virtual interrface vif;
  
  // Register this class
  `uvm_component_utils(Driver)
  
  // Constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // Build phase: get virtual interface handle from config DB
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual interrface)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", {"Virtual interface must be set for: ", get_full_name(), ".vif"});
  endfunction : build_phase
  
  // Run phase: receive transactions from sequence and drive DUT inputs
  virtual task run_phase(uvm_phase phase);
    forever begin
      seq_item_port.get_next_item(req);
      `uvm_info(get_type_name(), $sformatf("Received transaction: %s", req.sprint()), UVM_NONE);
      drive();
      seq_item_port.item_done();
    end
  endtask : run_phase
 
  // Drive DUT inputs based on the transaction
  virtual task drive();
    // Drive IRQ and Mask signals on the interface
    vif.IRQ  <= req.IRQ;
    vif.Mask <= req.Mask;

    // Initially deassert ACK
    vif.ACK <= 0;
    @(posedge vif.DRIVER.clk);

    // Check if all active IRQs are masked (corner case)
    no_unmasked_irqs = ((req.IRQ & ~req.Mask) == 8'b0);

    if (no_unmasked_irqs) begin
`uvm_info(get_type_name(),
          $sformatf("Corner case: No unmasked IRQs active (Mask=0x%0h); skipping IRQ_OUT wait and ACK assertion. Scoreboard will verify IRQ_OUT=0",
                    req.Mask),
          UVM_LOW);
    end else begin
      // Wait for IRQ_OUT to be asserted by DUT
      wait (vif.IRQ_OUT == 1);
      irq_id = vif.IRQ_ID;
      `uvm_info(get_type_name(),
                $sformatf("IRQ_OUT asserted with IRQ_ID=%0d", irq_id),
                UVM_LOW);

      // Assert ACK for one clock cycle to acknowledge interrupt
      vif.ACK <= 1;
      @(posedge vif.DRIVER.clk);
      vif.ACK <= 0;
    end
  endtask : drive

endclass : Driver