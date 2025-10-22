// -----------------------------------------------------------------------------
// 1) Basic Functionality: Known patterns, no masking
// -----------------------------------------------------------------------------
class basic_test_seq extends uvm_sequence#(seq_item);
  `uvm_object_utils(basic_test_seq)
  bit ok;
  
  function new(string name = "basic_test_seq");
    super.new(name);
  endfunction
  
  `uvm_declare_p_sequencer(Sequencer)
  
  virtual task body();
    // Case 1: IRQ0 only
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b00000001; // IRQ0 active
    req.Mask = 8'b00000000;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Generating transaction.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();
    
    // Case 2: IRQ6 only
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b01000000;
    req.Mask = 8'b00000000;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Generating transaction.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();

    // Case 3: IRQ0 and IRQ6 active, expect IRQ0
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b01000001;
    req.Mask = 8'b00000000;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Generating transaction.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();
  endtask
endclass



// -----------------------------------------------------------------------------
// 2) Random Functionality: Stress random IRQ/Mask combos
// -----------------------------------------------------------------------------
class random_test_seq extends uvm_sequence#(seq_item);
  `uvm_object_utils(random_test_seq)
  bit ok;
  
  function new(string name = "random_test_seq");
    super.new(name);
  endfunction
  
  `uvm_declare_p_sequencer(Sequencer)
  
  virtual task body();
    repeat (5) begin
      req = seq_item::type_id::create("req");
      wait_for_grant();
     ok = req.randomize() with {
    IRQ != 8'b0;
    (IRQ & ~Mask) != 8'b0;
};
      if (!ok) `uvm_error("RAND_FAIL", "Randomization failed!")
      `uvm_info(get_type_name(), ("Generating transaction.."), UVM_NONE);
      `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
      send_request(req);
      wait_for_item_done();
    end
  endtask
endclass


// -----------------------------------------------------------------------------
// 3) Reset Behavior: Interrupt before and after reset
// ---------------------------------------------------------------------------
class reset_test_seq extends uvm_sequence #(seq_item);
  `uvm_object_utils(reset_test_seq)

  function new(string name = "reset_test_seq");
    super.new(name);
  endfunction

  task body();
    seq_item req;
    `uvm_info(get_type_name(), "---- Reset Behavior Test Started ----", UVM_LOW)

    // Send interrupt before reset
    req = seq_item::type_id::create("req_before");
    start_item(req);
    req.IRQ = 8'b0000_0001;
    req.Mask = 8'b1111_1111;
    req.ACK  = 0;
    finish_item(req);

    `uvm_info(get_type_name(), "Interrupt sent BEFORE reset", UVM_LOW)

    // Call TB reset task via hierarchical path
    tbench_top.apply_reset(0); // assert reset
    tbench_top.apply_reset(1); // deassert reset

    `uvm_info(get_type_name(), "Reset applied", UVM_LOW)

    // Send interrupt after reset
    req = seq_item::type_id::create("req_after");
    start_item(req);
    req.IRQ = 8'b0000_0011;
    req.Mask = 8'b1111_1111;
    req.ACK  = 0;
    finish_item(req);

    `uvm_info(get_type_name(), "Interrupt sent AFTER reset", UVM_LOW)
    `uvm_info(get_type_name(), "---- Reset Behavior Test Completed ----", UVM_LOW)
  endtask
endclass


// -----------------------------------------------------------------------------
// 4) Corner Cases: Masking, ACK, extremes
// -----------------------------------------------------------------------------
class corner_test_seq extends uvm_sequence#(seq_item);
  `uvm_object_utils(corner_test_seq)
  bit ok;
  
  function new(string name = "corner_test_seq");
    super.new(name);
  endfunction
  
  `uvm_declare_p_sequencer(Sequencer)
  
  virtual task body();
        // ALL zeros
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b00000000;
    req.Mask = 8'b00000000;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Corner:ALL ZEROS.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();
    
    // All IRQs active, only IRQ0 unmasked
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b11111111;
    req.Mask = 8'b11111110;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Corner: All IRQs active, mask all but IRQ0.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();
    
    // No unmasked IRQs active
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b10101010;
    req.Mask = 8'b11111111;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Corner: No unmasked IRQs.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();


    // IRQ asserted, ACK immediately clears
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b00000001;
    req.Mask = 8'b00000000;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Corner: ACK immediately after IRQ.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();
    
        // Lowest priority only (IRQ7)
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b10000000;
    req.Mask = 8'b00000000;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Corner: Lowest priority IRQ7 active.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();
    
  endtask
endclass


// Directed Test: Corner case: All IRQ bits & Mask bits = ONES
class corner_ones_seq extends uvm_sequence#(seq_item);
  `uvm_object_utils(corner_ones_seq)
  bit ok;
  
  function new(string name = "corner_ones_seq");
    super.new(name);
  endfunction
  
  `uvm_declare_p_sequencer(Sequencer)
  
  virtual task body();
    //All ones
    req = seq_item::type_id::create("req");
    wait_for_grant();
    req.IRQ  = 8'b11111111;
    req.Mask = 8'b11111111;
    req.ACK  = 0;
    `uvm_info(get_type_name(), ("Corner: ALL ONES.."), UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("The transaction generated: %s", req.sprint()), UVM_NONE)
    send_request(req);
    wait_for_item_done();
    
  endtask
endclass

// -----------------------------------------------------------------------------
// 5) Masking Changes with Multiple IRQs Active
// ----------------------------------------------------------------------------- 
class mask_change_seq extends uvm_sequence#(seq_item);
  `uvm_object_utils(mask_change_seq)
  bit ok;
  
  function new(string name = "mask_change_seq");
    super.new(name);
  endfunction
  
  `uvm_declare_p_sequencer(Sequencer)
  
  virtual task body();
    seq_item req;

    // Start: multiple IRQs active (IRQ0, IRQ1, IRQ2)
    bit [7:0] irq_pattern = 8'b00000111; // IRQ0, IRQ1, IRQ2 active
    bit [7:0] mask_pattern;

    // Case 1: No mask (all enabled)
    mask_pattern = 8'b00000000;
    req = seq_item::type_id::create("req1");
    wait_for_grant();
    req.IRQ = irq_pattern;
    req.Mask = mask_pattern;
    req.ACK = 0;
    `uvm_info(get_type_name(), "Mask change test: No mask (all IRQs enabled)", UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("Transaction: %s", req.sprint()), UVM_NONE);
    send_request(req);
    wait_for_item_done();

    // Case 2: Mask IRQ0 and IRQ1
    mask_pattern = 8'b00000011;
    req = seq_item::type_id::create("req3");
    wait_for_grant();
    req.IRQ = irq_pattern;
    req.Mask = mask_pattern;
    req.ACK = 0;
    `uvm_info(get_type_name(), "Mask change test: Mask IRQ0 and IRQ1, expect IRQ2 highest priority", UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("Transaction: %s", req.sprint()), UVM_NONE);
    send_request(req);
    wait_for_item_done();

    // Case 3: Unmask IRQ0 again, keep others masked
    mask_pattern = 8'b00000010;
    req = seq_item::type_id::create("req4");
    wait_for_grant();
    req.IRQ = irq_pattern;
    req.Mask = mask_pattern;
    req.ACK = 0;
    `uvm_info(get_type_name(), "Mask change test: Unmask IRQ0, mask IRQ1, expect IRQ0 highest priority", UVM_NONE);
    `uvm_info(get_type_name(), $sformatf("Transaction: %s", req.sprint()), UVM_NONE);
    send_request(req);
    wait_for_item_done();

    `uvm_info(get_type_name(), "Mask change with multiple IRQs active test completed", UVM_LOW);
  endtask
endclass