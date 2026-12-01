class ral_base_test extends base_test;
	`uvm_component_utils(ral_base_test)
	`NEW_COMP
	function void skip_hardware_registers();//needed because status can be altered by dut too so even if software rights it there is a chance of DUT changing it which affects the correctness when read by the software again.
		uvm_resource_db#(bit)::set({"REG::",env.regmodel.status.get_full_name()},"NO_REG_BIT_BASH_TEST",1);
		uvm_resource_db#(bit)::set({"REG::", env.regmodel.int_status.get_full_name()},"NO_REG_BIT_BASH_TEST", 1);
		uvm_resource_db#(bit)::set({"REG::", env.regmodel.err_addr.get_full_name()},"NO_REG_BIT_BASH_TEST", 1);
	endfunction 
endclass

class apb_ral_bitbash extends ral_base_test; 
	`uvm_component_utils(apb_ral_bitbash)
	`NEW_COMP

	task run_phase(uvm_phase phase);
		uvm_reg_bit_bash_seq bitbash_seq;//checking each bit of the registers 

		bitbash_seq = uvm_reg_bit_bash_seq::type_id::create("bitbash_seq");
		bitbash_seq.model = env.regmodel;// register model to test

		skip_hardware_registers();// must be done before starting
		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this,100);
		bitbash_seq.start(null);
		phase.drop_objection(this);         
	endtask
endclass

class apb_ral_backdoor extends ral_base_test;
	`uvm_component_utils(apb_ral_backdoor)
	`NEW_COMP

	task run_phase(uvm_phase phase);
		uvm_status_e  status;
		uvm_reg_data_t read_data;
		uvm_reg_data_t peek_data;

		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this,100);

		env.regmodel.data.write(status, 32'hA5A5_A5A5);
		#1;
		env.regmodel.data.peek(status,peek_data);
		`uvm_info("BKDR", $sformatf("DATA : wrote 0xA5A5A5A5, peek gives 0x%0h", peek_data), UVM_LOW)
		if(peek_data !== 32'hA5A5_A5A5) `uvm_error("BKDR", "DATA peek value is wrong")

		// for CTRL
		env.regmodel.ctrl.write(status, 32'h5);
		#1;
		env.regmodel.ctrl.peek(status, peek_data);
		`uvm_info("BKDR", $sformatf("CTRL : wrote 0x5, peek gives 0x%0h", peek_data), UVM_LOW)
		if(peek_data !== 32'h5)
			`uvm_error("BKDR", "CTRL peek value is wrong")

		//backdoor write
		env.regmodel.data.poke(status, 32'h1234_5678);
		`uvm_info("BKDR", $sformatf("DATA : after poke, mirror value is 0x%0h", env.regmodel.data.get_mirrored_value()), UVM_LOW)

		env.regmodel.data.read(status, read_data);
		`uvm_info("BKDR", $sformatf("DATA : bus read after poke gives 0x%0h", read_data), UVM_LOW)
		if(read_data !== 32'h1234_5678)
			`uvm_error("BKDR", "bus read does not match the poked value")

		phase.drop_objection(this);
	endtask
endclass

class apb_ral_all extends ral_base_test;
	`uvm_component_utils(apb_ral_all)
	`NEW_COMP

	task run_phase(uvm_phase phase);
		uvm_reg_hw_reset_seq  reset_seq;
		uvm_reg_bit_bash_seq  bitbash_seq;
		seq_rw_all            rw_seq;
		seq_err               err_seq;
		seq_op                op_seq;

		reset_seq   = uvm_reg_hw_reset_seq::type_id::create("reset_seq");
		bitbash_seq = uvm_reg_bit_bash_seq::type_id::create("bitbash_seq");
		rw_seq      = seq_rw_all::type_id::create("rw_seq");
		err_seq     = seq_err::type_id::create("err_seq");
		op_seq      = seq_op::type_id::create("op_seq");

		reset_seq.model   = env.regmodel;
		bitbash_seq.model = env.regmodel;
		skip_hardware_registers();
		uvm_config_db#(int)::set(null, "*", "count", 5);

		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this, 100);

		reset_seq.start(null);                 // check reset values
		bitbash_seq.start(null);               // bit bash
		rw_seq.start(env.agent.sqr);           // random write and read
		err_seq.start(env.agent.sqr);          // wrong addresses
		op_seq.start(env.agent.sqr);           // start operation, check status and interrupt
		phase.drop_objection(this);
	endtask
endclass
