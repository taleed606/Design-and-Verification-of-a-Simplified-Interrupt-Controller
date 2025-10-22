interface interrface(input logic clk,Rstn);
  
  //declaring the signals
  logic [7:0] IRQ;
  logic [7:0] Mask;
  logic ACK;
  logic IRQ_OUT;
  logic [2:0] IRQ_ID; 

  //driver clocking block
  clocking driver_cb @(posedge clk);
    default input #1 output #1;
    output IRQ;
    output Mask;
    output ACK;
  endclocking
  
  
  //monitor clocking block
  clocking monitor_cb @(posedge clk);
    default input #1 output #1;
    input  IRQ;
    input  Mask;
    input  ACK;
    input IRQ_OUT;
    input IRQ_ID;
  endclocking
  
  //driver modport
  modport DRIVER  (clocking driver_cb,input clk,Rstn);

  //monitor modport  
  modport MONITOR (clocking monitor_cb,input clk,Rstn);
  
endinterface