class apb_reg_block extends uvm_reg_block;
    `uvm_object_utils(apb_reg_block)

    rand ctrl_reg       ctrl;
    rand status_reg     status;
    rand data_reg       data;
    rand id_reg         id;
    rand int_status_reg int_status;
    rand int_en_reg     int_en;
    rand err_addr_reg   err_addr;

    function new(string name ="apb_reg_block");
        super.new(name,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();

        // map : name, base address, bus width in bytes, endianness
        default_map = create_map("default_map",'h0,4,UVM_LITTLE_ENDIAN);//creating a empty map

        //CTRL 0x00
        ctrl = ctrl_reg::type_id::create("ctrl");
        ctrl.configure(this,null,"");//configuring the register
        ctrl.build();
        ctrl.add_hdl_path_slice("ctrl_en",0,1);
        ctrl.add_hdl_path_slice("ctrl_mode",1,2);
        default_map.add_reg(ctrl,'h00,"RW");//adding reg to the map 

        //STATUS 0x04
        status = status_reg::type_id::create("status");
        status.configure(this,null,"");
        status.build();
        status.add_hdl_path_slice("st_busy",0,1);
        status.add_hdl_path_slice("st_done",1,1);
        default_map.add_reg(status,'h04,"RW");

        //DATA 0x08
        data = data_reg::type_id::create("data");
        data.configure(this,null,"");
        data.build();
        data.add_hdl_path_slice("data_reg",0,32);
        default_map.add_reg(data,'h08,"RW");

        //ID 0x0C const
        // ADDR_ID :prdata = ID_VALUE;(from the design file)
		id = id_reg::type_id::create("id");
        id.configure(this,null,"");
        id.build();
        default_map.add_reg(id,'h0C,"RW");//can be RO too since no write can be done and here no backdoor since no hdl_path 

        // ---------------- INT_STATUS 0x10 ----------------
        int_status = int_status_reg::type_id::create("int_status");
        int_status.configure(this,null,"");
        int_status.build();
        int_status.add_hdl_path_slice("int_status",0,2);
        default_map.add_reg(int_status,'h10,"RW");

        // ---------------- INT_EN 0x14 ----------------
        int_en = int_en_reg::type_id::create("int_en");
        int_en.configure(this,null,"");
        int_en.build();
        int_en.add_hdl_path_slice("int_en",0,2);
        default_map.add_reg(int_en,'h14,"RW");

        // ---------------- ERR_ADDR 0x18 ----------------
        err_addr = err_addr_reg::type_id::create("err_addr");
        err_addr.configure(this,null,"");
        err_addr.build();
        err_addr.add_hdl_path_slice("err_addr",0,8);
        default_map.add_reg(err_addr,'h18,"RW");

        // RTL root of the block (top module -> DUT instance)
        add_hdl_path("top.dut","RTL");//topmodule.dut

        lock_model();
    endfunction
endclass
