//Taleed Hamadneh 1220006
//DUT RTL Code
module Interrupt_Controller(clk,Rstn,IRQ,IRQ_OUT,IRQ_ID,ACK,Mask);
  //input signals
  input logic clk, Rstn, ACK;
  input logic [7:0] IRQ;
  input logic [7:0] Mask;
  
  //output signals
  output logic IRQ_OUT;
  output logic [2:0] IRQ_ID;
  
  //intermediate signals
  logic [7:0] Mask_reg;
  logic [7:0] pending;
  logic [7:0] filtered_interrupts;
  
  // Outputs from the encoder
  logic [2:0] encoded_id;
  logic irq_valid;
  
  //priority encoder, IRQ0 is higher than IRQ7
   always_comb begin
    irq_valid = 1'b0;
    if (filtered_interrupts[0]) begin encoded_id = 3'b000; irq_valid = 1; end
    else if (filtered_interrupts[1]) begin encoded_id = 3'b001; irq_valid = 1; end
    else if (filtered_interrupts[2]) begin encoded_id = 3'b010; irq_valid = 1; end
    else if (filtered_interrupts[3]) begin encoded_id = 3'b011; irq_valid = 1; end
    else if (filtered_interrupts[4]) begin encoded_id = 3'b100; irq_valid = 1; end
    else if (filtered_interrupts[5]) begin encoded_id = 3'b101; irq_valid = 1; end
    else if (filtered_interrupts[6]) begin encoded_id = 3'b110; irq_valid = 1; end
    else if (filtered_interrupts[7]) begin encoded_id = 3'b111; irq_valid = 1; end
  end

  //Asynch active low reset, active high clk with freq = 100MHz
  always_ff @(posedge clk, negedge Rstn) begin 
    if (!Rstn) begin
      //clear the intermediate signals
      pending <= 8'b0;
      Mask_reg <=8'b0;	
    end
  else begin 
	  Mask_reg <= Mask; //get the mask value from the input
      pending <= (pending | IRQ); //keep old pending
       if (ACK)	// ack is synch with clock
         pending[IRQ_ID] <= 1'b0; //clear the pending bit after ACK
    end
  end
    always_comb begin
	    filtered_interrupts = pending & ~Mask_reg; // 1 in pending & 0 in mask
	    IRQ_ID  = encoded_id; //output of the encoder
	    IRQ_OUT = irq_valid; //output of the encoder
  end
endmodule




