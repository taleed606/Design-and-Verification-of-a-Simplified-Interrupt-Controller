class op_test extends base_test;

  `uvm_component_utils(op_test)
  
 // sequence instance 
  basic_test_seq seq;
   random_test_seq seq2;
  reset_test_seq seq3;
  corner_test_seq seq4;
  corner_ones_seq seq6;
  mask_change_seq seq5;

  // constructor
  function new(string name = "op_test",uvm_component parent=null);
    super.new(name,parent);
    seq = basic_test_seq::type_id::create("seq");
    seq2 = random_test_seq::type_id::create("seq2");
    seq3= reset_test_seq::type_id::create("seq3");
    seq4 = corner_test_seq::type_id::create("seq4");
    seq5 = mask_change_seq::type_id::create("seq5");
    seq6 = corner_ones_seq::type_id::create("seq6");
  endfunction : new

  // build_phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction : build_phase
  

  // run_phase - starting the test
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);
    
    seq.start(env.agnt.sequencer);
//     seq2.start(env.agnt.sequencer);
//     seq3.start(env.agnt.sequencer);
//     seq4.start(env.agnt.sequencer);
//     seq5.start(env.agnt.sequencer);
//     seq6.start(env.agnt.sequencer);
    
    phase.drop_objection(this);
    
    //set a drain-time for the environment if desired
   phase.phase_done.set_drain_time(this, 50);
  endtask : run_phase
  
endclass : op_test