class apb_coverage extends uvm_subscriber #(apb_tx);
	`uvm_component_utils(apb_coverage)
   	 apb_tx tx;

	covergroup cg;
		option.per_instance = 1;

		cp_addr : coverpoint tx.paddr {
			bins ctrl       = {32'h00};
			bins status     = {32'h04};
			bins data       = {32'h08};
			bins id         = {32'h0C};
			bins int_status = {32'h10};
			bins int_en     = {32'h14};
			bins err_addr   = {32'h18};
			bins unmapped   = default;
		}

		cp_rw  : coverpoint tx.pwrite  { bins read = {0}; bins write = {1}; }
		cp_err : coverpoint tx.pslverr { bins ok   = {0}; bins error = {1}; }

		cp_ctrl_mode : coverpoint tx.pwdata[2:1] iff (tx.pwrite && tx.paddr == 32'h0) {
			bins mode[] = {[0:3]};
		}

		cx_addr_rw : cross cp_addr,cp_rw;
		cx_err_rw  : cross cp_err,cp_rw;
	endgroup

	function new(string name, uvm_component parent);
		super.new(name, parent);
		cg = new();
	endfunction

	function void write(apb_tx t);
		tx = t;
		cg.sample();
	endfunction

	function void report_phase(uvm_phase phase);
		`uvm_info("APB_COV",$sformatf("Functional coverage = %0.2f%%",cg.get_inst_coverage()),UVM_LOW)
	endfunction
endclass
