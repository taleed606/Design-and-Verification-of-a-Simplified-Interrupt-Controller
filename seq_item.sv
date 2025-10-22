class seq_item extends uvm_sequence_item; 
  
  //All input and output Fields
  //Inputs
  rand bit [7:0] IRQ;
  rand bit [7:0] Mask;
  
  //outputs
  bit ACK; //from the cpu
  bit IRQ_OUT ;
  bit [2:0] IRQ_ID;
  
 
  //Utility and Field macros & regestration
  `uvm_object_utils_begin(seq_item)
    `uvm_field_int(IRQ,UVM_ALL_ON)
    `uvm_field_int(Mask,UVM_ALL_ON)
    `uvm_field_int(ACK,UVM_ALL_ON)
    `uvm_field_int(IRQ_OUT,UVM_ALL_ON)
    `uvm_field_int(IRQ_ID,UVM_ALL_ON)
   `uvm_object_utils_end
  
  
  //Constructor
  function new(string name = "seq_item");
    super.new(name);
  endfunction
  
endclass