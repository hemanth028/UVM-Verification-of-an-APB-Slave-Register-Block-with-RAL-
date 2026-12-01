module top;
	reg clk;
	reg rst_n;

	apb_intf pif(.clk(clk),.rst_n(rst_n));

	apb_slave #(.WAIT_STATES(1), .OP_CYCLES(4)) dut(
		.pclk(clk),
		.presetn(rst_n),
		.psel(pif.psel),
		.penable(pif.penable),
		.pwrite(pif.pwrite),
		.paddr(pif.paddr),
		.pwdata(pif.pwdata),
		.prdata(pif.prdata),
		.pready(pif.pready),
		.pslverr(pif.pslverr),
		.irq(pif.irq)
	);

	always #5 clk=~clk;

	initial begin
		clk=0;
		rst_n=0;
		repeat(5) @(posedge clk);
		@(negedge clk);
		rst_n=1;
	end
	initial begin
		uvm_config_db#(virtual apb_intf)::set(null,"*","VIF",pif);
		run_test();
	end
endmodule
