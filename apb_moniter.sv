class apb_monitor extends uvm_monitor;

    `uvm_component_utils(apb_monitor)
 
  	 uvm_analysis_port #(apb_tx) ap_port;

    `NEW_COMP

    apb_tx tx;
    virtual apb_intf vif;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_port = new("ap_port", this);
        `uvm_info("APB_MON","build_phase of apb_monitor",UVM_HIGH)

        if(!uvm_config_db#(virtual apb_intf)::get(this,"","VIF",vif))
            `uvm_fatal("APB_MON","Unsuccessfull retrieval")
        else
            `uvm_info("APB_MON","Successfull retrieval",UVM_HIGH)
    endfunction

    task run_phase(uvm_phase phase);
        forever begin

            @(vif.mon_cb);
	        if(vif.mon_cb.psel === 1'b1 && vif.mon_cb.penable === 1'b1 && vif.mon_cb.pready === 1'b1) begin
                tx = apb_tx::type_id::create("tx");
                tx.pwrite  = vif.mon_cb.pwrite;
                tx.paddr   = vif.mon_cb.paddr;
                tx.pwdata  = vif.mon_cb.pwdata;
                tx.prdata  = vif.mon_cb.prdata;
                tx.pslverr = vif.mon_cb.pslverr;

                ap_port.write(tx);
                `uvm_info("APB_MON",$sformatf("Captured : %s",tx.convert2string()),UVM_HIGH)
            end
        end
    endtask
endclass
