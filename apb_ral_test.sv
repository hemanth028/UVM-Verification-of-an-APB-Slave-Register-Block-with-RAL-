class seq_bad_addr extends base_seq;
	`uvm_object_utils(seq_bad_addr)
	`NEW_OBJ

	task body();
		apb_write(32'h0000_001C, 32'h1);//no 0X1C address present so throws error
	endtask
endclass

class apb_ral_smoke extends base_test;
	`uvm_component_utils(apb_ral_smoke)

	`NEW_COMP
	task run_phase(uvm_phase phase);
		uvm_status_e   status;
		uvm_reg_data_t rdata;
		seq_wr_rd      seq;

		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this,100);

		//front-door write's then read through the register model
		env.regmodel.data.write(status, 32'hDEAD_BEEF);
		#1;   
		`uvm_info("SMOKE",$sformatf("write DATA : status=%s mirror=0x%08h",status.name(), env.regmodel.data.get_mirrored_value()),UVM_LOW)

		env.regmodel.data.read(status, rdata);
		#1;
		`uvm_info("SMOKE",$sformatf("read  DATA : status=%s rdata=0x%08h mirror=0x%08h",status.name(), rdata, env.regmodel.data.get_mirrored_value()),UVM_LOW)

		// const reg
		env.regmodel.id.read(status, rdata);
		`uvm_info("SMOKE",$sformatf("read  ID   : status=%s rdata=0x%08h",status.name(), rdata),UVM_LOW)

		// NO RAL use
		seq = seq_wr_rd::type_id::create("seq");
		uvm_config_db#(int)::set(null,"*","count",1);
		seq.start(env.agent.sqr);
		#1;
		`uvm_info("SMOKE",$sformatf("raw seq done : DATA mirror=0x%08h (changed without RAL)",env.regmodel.data.get_mirrored_value()),UVM_LOW)
		phase.drop_objection(this);
	endtask
endclass

class apb_ral_hw_reset extends base_test;
	`uvm_component_utils(apb_ral_hw_reset)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		uvm_reg_hw_reset_seq seq; //inbuilt
		seq = uvm_reg_hw_reset_seq::type_id::create("seq");
		seq.model = env.regmodel;

		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this,100);
		seq.start(null);        // register ops use the map's sequencer
		phase.drop_objection(this);
	endtask
endclass

//desired/mirror,update,miror check,W1C,RC,RO 
class apb_ral_basic extends base_test;
	`uvm_component_utils(apb_ral_basic)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		uvm_status_e   sts;
		uvm_reg_data_t rdata;
		seq_bad_addr   bad;
		apb_reg_block  rm = env.regmodel;     

		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this,100);

		rm.ctrl.enable.set(1'b1);
		rm.ctrl.mode.set(2'b10);
		`uvm_info("RAL_A",$sformatf("before update : desired=0x%0h mirror=0x%0h needs_update=%0b",rm.ctrl.get(), rm.ctrl.get_mirrored_value(), rm.ctrl.needs_update()),UVM_LOW)
		rm.ctrl.update(sts);
		#1;
		`uvm_info("RAL_A",$sformatf("after  update : desired=0x%0h mirror=0x%0h needs_update=%0b",rm.ctrl.get(), rm.ctrl.get_mirrored_value(), rm.ctrl.needs_update()),UVM_LOW)
		rm.ctrl.mirror(sts, UVM_CHECK);

		repeat(3) begin
			if(!rm.data.randomize())
				`uvm_error("RAL_B","randomize failed")
			rm.data.update(sts);
			#1;
			rm.data.mirror(sts, UVM_CHECK);
		end

		repeat(30) begin
			rm.status.read(sts, rdata);
			if(rdata[1]) break;
		end
		if(rdata[1] !== 1'b1) `uvm_error("RAL_C","STATUS.done never set")

		rm.int_status.read(sts, rdata);
		`uvm_info("RAL_C",$sformatf("INT_STATUS=0x%0h",rdata),UVM_LOW)
		if(rdata[0] !== 1'b1) `uvm_error("RAL_C","done_int not set")

		rm.int_status.write(sts, 32'h1);    
		#1;
		`uvm_info("RAL_C",$sformatf("after W1C : mirror done_int=%0b",rm.int_status.done_int.get_mirrored_value()),UVM_LOW)
		rm.int_status.read(sts, rdata);
		`uvm_info("RAL_C",$sformatf("INT_STATUS now=0x%0h",rdata),UVM_LOW)
		if(rdata[0] !== 1'b0) `uvm_error("RAL_C","done_int not cleared by W1C")

		bad = seq_bad_addr::type_id::create("bad");
		bad.start(env.agent.sqr);             // raw access, not through RAL
		rm.err_addr.read(sts, rdata);
		#1;
		`uvm_info("RAL_D",$sformatf("ERR_ADDR first read=0x%0h  mirror after read=0x%0h",rdata, rm.err_addr.get_mirrored_value()),UVM_LOW)
		if(rdata !== 32'h1C) `uvm_error("RAL_D","ERR_ADDR should be 0x1C")
		rm.err_addr.read(sts, rdata);
		`uvm_info("RAL_D",$sformatf("ERR_ADDR second read=0x%0h",rdata),UVM_LOW)
		if(rdata !== 32'h0) `uvm_error("RAL_D","ERR_ADDR not cleared by read")

		rm.id.write(sts, 32'h1234);
		#1;
		rm.id.mirror(sts, UVM_CHECK);         // reads DUT, compares with mirror (0xAB01)
		#1;
		`uvm_info("RAL_E",$sformatf("ID after write 0x1234 : mirror=0x%0h",rm.id.get_mirrored_value()),UVM_LOW)

		phase.drop_objection(this);
	endtask
endclass
