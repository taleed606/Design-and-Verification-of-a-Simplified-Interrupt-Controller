`include "Ref_model.sv"
class Scoreboard extends uvm_scoreboard;

  // Queue to store transactions received from the monitor
  seq_item pkt_qu[$];

  // Reference model instance for expected behavior calculation
  RefModel refm;

  // Store previous pending requests and expected outputs
  logic [7:0] latched_pending;
  int expected_id;
  int expected_irq_out;

  // Analysis port to receive transactions from the monitor
  uvm_analysis_imp#(seq_item, Scoreboard) item_collected_export;

  `uvm_component_utils(Scoreboard)

  // Constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build phase: initialize port and reference model
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_collected_export = new("item_collected_export", this);
    refm = new();
    latched_pending = 8'b0;
  endfunction

  // Write method called by analysis port: enqueue received transactions
  virtual function void write(seq_item pkt);
    pkt_qu.push_back(pkt);
  endfunction

  // Run phase: process transactions, update reference model, and check results
  task run_phase(uvm_phase phase);
    seq_item item;

    forever begin
      wait(pkt_qu.size() > 0);
      item = pkt_qu.pop_front();

      // Update the reference model with new IRQ values
      refm.update_irq(item.IRQ);


      `uvm_info("Scoreboard", $sformatf(
        "Before calling refm.compute: IRQ=0x%0h, Mask=0x%0h, ACK=%0h", 
        item.IRQ, item.Mask, item.ACK
      ), UVM_MEDIUM)

      // Compute expected outputs based on current mask
      refm.compute(item.Mask);
      
      
      // Clear pending IRQ if ACK asserted
      if (item.ACK == 1) begin
        refm.ack();
      end
      
      expected_id = refm.getId();
      expected_irq_out = refm.getIRQ_OUT();

      // Compare expected vs actual outputs and report mismatches
      if (expected_irq_out !== item.IRQ_OUT || expected_id !== item.IRQ_ID) begin
        `uvm_error(get_type_name(), $sformatf(
          "Mismatch Detected: Expected IRQ_ID = %0d, IRQ_OUT = %0d | Got IRQ_ID = %0d, IRQ_OUT = %0d",
          expected_id, expected_irq_out, item.IRQ_ID, item.IRQ_OUT
        ))
      end else begin
        `uvm_info(get_type_name(), $sformatf(
          "Match: IRQ_ID = %0d, IRQ_OUT = %0d",
          item.IRQ_ID, item.IRQ_OUT
        ), UVM_LOW)
      end
    end
  endtask

endclass
