class RefModel; 	
	// Data members
	int IRQ_ID;
	int IRQ_OUT; 
	logic [7:0] pending;
	
	// Constructor
	function new();
		IRQ_ID = 0;
		IRQ_OUT = 0;
		pending = 8'b0;
	endfunction				   

	// Update pending interrupts by setting bits for new IRQs asserted
	task update_irq(logic [7:0] new_irq);
		pending |= new_irq;
	endtask
  
	// Compute IRQ_ID and IRQ_OUT based on pending interrupts and mask
	task compute(logic [7:0] mask);
		logic [7:0] filtered;
		filtered = pending & ~mask;
		`uvm_info("RefModel", $sformatf("compute called with pending=0x%0h, mask=0x%0h, filtered=0x%0h", pending, mask, filtered), UVM_MEDIUM)
		IRQ_OUT = 0;
		IRQ_ID = 0;

		// Priority encoder logic: IRQ0 highest priority
		for (int i = 0; i < 8; i++) begin
			if (filtered[i]) begin
				IRQ_ID = i;
				IRQ_OUT = 1;
				break;
			end
		end
	endtask 
  
	// Acknowledge task: clears the pending bit for the current IRQ_ID if active
	task ack();
		if (IRQ_OUT == 1) begin
			pending[IRQ_ID] = 0;
		end
	endtask
  
	// Getter functions
	function int getId();  
		return IRQ_ID;	
	endfunction
	
	function int getIRQ_OUT();
		return IRQ_OUT;
	endfunction

endclass