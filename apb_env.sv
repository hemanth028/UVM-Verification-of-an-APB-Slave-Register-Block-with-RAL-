class apb_env extends uvm_env;
	`uvm_component_utils(apb_env)

	`NEW_COMP

	apb_agent agent;
	apb_sbd sbd;

	// RAL
	apb_reg_block regmodel;
	apb_adapter adapter;
	uvm_reg_predictor #(apb_tx) predictor;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		`uvm_info("APB_ENV","Inside ENV",UVM_HIGH)
		agent = apb_agent::type_id::create("agent",this);
		sbd   = apb_sbd::type_id::create("sbd",this);

		regmodel  = apb_reg_block::type_id::create("regmodel");
		regmodel.build();
		adapter   = apb_adapter::type_id::create("adapter");
		predictor = uvm_reg_predictor#(apb_tx)::type_id::create("predictor",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		agent.mon.ap_port.connect(sbd.ap_imp);
		// front door : RAL -> adapter -> sequencer -> driver
		regmodel.default_map.set_sequencer(agent.sqr, adapter);
		// explicit prediction : monitor -> predictor -> mirror
		regmodel.default_map.set_auto_predict(0);
		predictor.map     = regmodel.default_map;
		predictor.adapter = adapter;
		agent.mon.ap_port.connect(predictor.bus_in);
		regmodel.reset();
	endfunction
endclass
