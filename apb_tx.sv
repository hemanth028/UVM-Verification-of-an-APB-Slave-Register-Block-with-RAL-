class apb_tx extends uvm_sequence_item;

    rand bit         pwrite;       
    rand bit [31:0]  paddr;
    rand bit [31:0]  pwdata;
    rand bit [3:0]   delay;        
         bit [31:0]  prdata;
         bit         pslverr;

    constraint c_delay { 
		delay inside {[0:3]}; 
	}

    `uvm_object_utils_begin(apb_tx)
        `uvm_field_int(pwrite,  UVM_ALL_ON)
        `uvm_field_int(paddr,   UVM_ALL_ON)
        `uvm_field_int(pwdata,  UVM_ALL_ON)
        `uvm_field_int(delay,   UVM_ALL_ON)
        `uvm_field_int(prdata,  UVM_ALL_ON)
        `uvm_field_int(pslverr, UVM_ALL_ON)
    `uvm_object_utils_end

    `NEW_OBJ

    virtual function string convert2string();
        return $sformatf("%s addr=0x%08h wdata=0x%08h rdata=0x%08h slverr=%0b",pwrite ? "WR" : "RD", paddr, pwdata, prdata, pslverr);
    endfunction

endclass
