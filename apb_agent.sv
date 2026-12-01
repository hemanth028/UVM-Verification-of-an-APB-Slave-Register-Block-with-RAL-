class apb_agent extends uvm_agent;
	`uvm_component_utils(apb_agent)

	`NEW_COMP

	apb_monitor mon;
	apb_sqr sqr;
	apb_driver drv;
	apb_coverage cov;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		`uvm_info("APB_AGENT","Inside agents",UVM_HIGH)
		mon = apb_monitor::type_id::create("mon",this);
		sqr = apb_sqr::type_id::create("sqr",this);
		drv = apb_driver::type_id::create("drv",this);
		cov = apb_coverage::type_id::create("cov",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		drv.seq_item_port.connect(sqr.seq_item_export);
		mon.ap_port.connect(cov.analysis_export);
	endfunction
endclass
