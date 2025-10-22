`include "interface.sv"
`include "base_test.sv"
`include "op_test.sv"

module tbench_top;
  //clock and reset signal declaration
  bit clk;
  bit reset;
  
  //clock generation
  always #5 clk = ~clk;
  
  //reset Generation
  initial begin
    reset = 0;
    #5 reset =1;
  end
  
  task automatic apply_reset(bit rst_value, int cycles = 2);
    int i;
    reset = rst_value;
    for (i = 0; i < cycles; i++) @(posedge clk);
  endtask

  //interface instance
  interrface intf(clk,reset);

  //DUT instance
  Interrupt_Controller PIC(.clk(intf.clk), .Rstn(intf.Rstn), .IRQ(intf.IRQ), .IRQ_OUT(intf.IRQ_OUT), .IRQ_ID(intf.IRQ_ID) , .ACK(intf.ACK), .Mask(intf.Mask));

  //passing the interface handle
  initial begin 
    uvm_config_db#(virtual interrface)::set(uvm_root::get(),"*","vif",intf);
    $dumpfile("dump.vcd"); 
    $dumpvars;
  end
  
  //calling test
  initial begin 
    run_test("op_test");
  end
endmodule