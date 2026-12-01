class base_test extends uvm_test;
	`uvm_component_utils(base_test)

	`NEW_COMP
	apb_env env;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		`uvm_info("BASE_TEST","Inside base_test",UVM_HIGH)
		env = apb_env::type_id::create("env",this);
	endfunction

	function void end_of_elaboration_phase(uvm_phase phase);
		super.end_of_elaboration_phase(phase);
		uvm_top.print_topology();
	endfunction

	task start_seq(uvm_phase phase, uvm_sequence_base seq);
		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this,100);
		seq.start(env.agent.sqr);
		phase.drop_objection(this);
	endtask

	function void report_phase(uvm_phase phase);
		super.report_phase(phase);
		if(apb_common::match > 0 && apb_common::mismatch == 0) begin
			`uvm_info("sbd report","#####TEST PASSED######",UVM_NONE)
		end
		else begin
			`uvm_info("sbd report","#####TEST FAILED######",UVM_NONE)
		end
		`uvm_info("sbd report",$sformatf("Matches=%0d   mismatches=%0d",apb_common::match,apb_common::mismatch),UVM_NONE)
	endfunction
endclass

class apb_1wr_1rd extends base_test;
	`uvm_component_utils(apb_1wr_1rd)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		seq_wr_rd seq;
		seq = seq_wr_rd::type_id::create("seq");
		uvm_config_db#(int)::set(null,"*","count",1);
		start_seq(phase,seq);
	endtask
endclass

class apb_reset_rd extends base_test;
	`uvm_component_utils(apb_reset_rd)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		seq_reset_rd seq;
		seq = seq_reset_rd::type_id::create("seq");
		start_seq(phase,seq);
	endtask
endclass

class apb_rw_all extends base_test;
	`uvm_component_utils(apb_rw_all)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		seq_rw_all seq;
		seq = seq_rw_all::type_id::create("seq");
		uvm_config_db#(int)::set(null,"*","count",10);
		start_seq(phase,seq);
	endtask
endclass

class apb_err extends base_test;
	`uvm_component_utils(apb_err)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		seq_err seq;
		seq = seq_err::type_id::create("seq");
		start_seq(phase,seq);
	endtask
endclass

class apb_op extends base_test;
	`uvm_component_utils(apb_op)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		seq_op seq;
		seq = seq_op::type_id::create("seq");
		start_seq(phase,seq);
	endtask
endclass

class apb_all extends base_test;
	`uvm_component_utils(apb_all)

	`NEW_COMP

	task run_phase(uvm_phase phase);
		seq_reset_rd s_rst;
		seq_wr_rd    s_wr;
		seq_rw_all   s_rw;
		seq_err      s_err;
		seq_op       s_op;

		s_rst = seq_reset_rd::type_id::create("s_rst");
		s_wr  = seq_wr_rd::type_id::create("s_wr");
		s_rw  = seq_rw_all::type_id::create("s_rw");
		s_err = seq_err::type_id::create("s_err");
		s_op  = seq_op::type_id::create("s_op");

		uvm_config_db#(int)::set(null,"*","count",5);

		phase.raise_objection(this);
		phase.phase_done.set_drain_time(this,100);
		s_rst.start(env.agent.sqr);
		s_wr.start(env.agent.sqr);
		s_rw.start(env.agent.sqr);
		s_err.start(env.agent.sqr);
		s_op.start(env.agent.sqr);
		phase.drop_objection(this);
	endtask
endclass
