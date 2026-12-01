class apb_adapter extends uvm_reg_adapter;
    `uvm_object_utils(apb_adapter)

    function new(string name = "apb_adapter");
        super.new(name);
        supports_byte_enable = 0;   
        provides_responses   = 0;   
	endfunction

    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
       apb_tx tx = apb_tx::type_id::create("tx");
        tx.pwrite = (rw.kind == UVM_WRITE) ? 1'b1 : 1'b0;
        tx.paddr  = rw.addr;
        tx.pwdata = (rw.kind == UVM_WRITE) ? rw.data : 32'h0;
        tx.delay  = 0;              
        `uvm_info("APB_ADAPTER",$sformatf("reg2bus : %s",tx.convert2string()),UVM_HIGH)
        return tx;
    endfunction

    virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
        apb_tx tx;
        if(!$cast(tx,bus_item)) begin
            `uvm_fatal("APB_ADAPTER","bus2reg : item is not an apb_tx")
            return;
        end
        rw.kind   = tx.pwrite ? UVM_WRITE : UVM_READ;
        rw.addr   = tx.paddr;
        rw.data   = tx.pwrite ? tx.pwdata : tx.prdata;
        rw.status = tx.pslverr ? UVM_NOT_OK : UVM_IS_OK;
       `uvm_info("APB_ADAPTER",$sformatf("bus2reg : %s",tx.convert2string()),UVM_HIGH)
    endfunction
endclass
