class apb_sqr extends uvm_sequencer#(apb_tx);
	`uvm_component_utils(apb_sqr)

	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		`uvm_info("APB_SEQUENCER","Executing sequencer",UVM_HIGH)
	endfunction

endclass
