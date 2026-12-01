class apb_driver extends uvm_driver #(apb_tx);

    `uvm_component_utils(apb_driver)
    `NEW_COMP

    virtual apb_intf vif;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(!uvm_config_db#(virtual apb_intf)::get(this,"","VIF",vif))
            `uvm_fatal("APB_DRIVER","Unsuccessful retrieve of interface")
        else
            `uvm_info("APB_DRIVER","Successfully retrieved",UVM_HIGH)

    endfunction

    task run_phase(uvm_phase phase);

        vif.drv_cb.psel    <= 1'b0;
        vif.drv_cb.penable <= 1'b0;
        vif.drv_cb.pwrite  <= 1'b0;
        vif.drv_cb.paddr   <= '0;
        vif.drv_cb.pwdata  <= '0;
    
        wait(vif.rst_n === 1'b1);

        forever begin
            seq_item_port.get_next_item(req);
            drive_tx(req);
            seq_item_port.item_done();
        end
    endtask

    task drive_tx(apb_tx tx);
        int unsigned timeout = 0;
        repeat(tx.delay) @(vif.drv_cb);
        @(vif.drv_cb);

        //SETUP phase
        vif.drv_cb.psel    <= 1'b1;
        vif.drv_cb.penable <= 1'b0;
        vif.drv_cb.pwrite  <= tx.pwrite;
        vif.drv_cb.paddr   <= tx.paddr;
        vif.drv_cb.pwdata  <= (tx.pwrite) ? tx.pwdata : 32'h0;
        @(vif.drv_cb);
		//ACCESS phase 
        vif.drv_cb.penable <= 1'b1;
        @(vif.drv_cb);
       
        while(vif.drv_cb.pready !== 1'b1) begin
            @(vif.drv_cb);
            timeout++;
            if(timeout > 100) begin
                `uvm_error("APB_DRIVER","Timeout waiting for PREADY")
                break;
            end
        end
      
        tx.prdata  = vif.drv_cb.prdata;
        tx.pslverr = vif.drv_cb.pslverr;

        vif.drv_cb.psel    <= 1'b0;
        vif.drv_cb.penable <= 1'b0;
        `uvm_info("APB_DRIVER",$sformatf("Driven : %s",tx.convert2string()),UVM_HIGH)
    endtask
endclass
