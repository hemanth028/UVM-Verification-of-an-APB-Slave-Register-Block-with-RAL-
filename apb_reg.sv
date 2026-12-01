//0x00 = CTRL : RW 
class ctrl_reg extends uvm_reg;
    `uvm_object_utils(ctrl_reg)

    rand uvm_reg_field enable;   // [0]
    rand uvm_reg_field mode;     // [2:1]

    function new(string name ="ctrl_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        enable = uvm_reg_field::type_id::create("enable");
        enable.configure(this, 1, 0, "RW", 0, 1'h0, 1, 1, 0);//parent,size,lsb_pos,access,volatile,reset,has_reset,rand,individual_access

        mode = uvm_reg_field::type_id::create("mode");
        mode.configure(this,2,1,"RW",0,2'h0,1,1,0);
    endfunction
endclass

// 0x04= STATUS : RO
class status_reg extends uvm_reg;
    `uvm_object_utils(status_reg)

    uvm_reg_field busy;          // [0]
    uvm_reg_field done;          // [1]

    function new(string name ="status_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        busy = uvm_reg_field::type_id::create("busy");
        busy.configure(this,1,0,"RO",1,1'h0,1,0,0);

        done = uvm_reg_field::type_id::create("done");
        done.configure(this,1,1,"RO",1,1'h0,1,0,0);
    endfunction
endclass

//  0x08 DATA : RW
class data_reg extends uvm_reg;
    `uvm_object_utils(data_reg)

    rand uvm_reg_field data;     // [31:0]

    function new(string name ="data_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        data = uvm_reg_field::type_id::create("data");
        data.configure(this,32,0,"RW",0,32'h0,1,1,0);
    endfunction
endclass

//  0x0C ID : RO 
class id_reg extends uvm_reg;
    `uvm_object_utils(id_reg)

    uvm_reg_field id;            // [15:0]

    function new(string name ="id_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        id = uvm_reg_field::type_id::create("id");
        id.configure(this,16,0,"RO",0,16'hAB01,1,0,0);
    endfunction
endclass

//0x10 INT_STATUS : W1C
class int_status_reg extends uvm_reg;
    `uvm_object_utils(int_status_reg)

    rand uvm_reg_field done_int; // [0]
    rand uvm_reg_field err_int;  // [1]

    function new(string name ="int_status_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        done_int = uvm_reg_field::type_id::create("done_int");
        done_int.configure(this,1,0,"W1C",1,1'h0,1,1,0);

        err_int = uvm_reg_field::type_id::create("err_int");
        err_int.configure(this,1,1,"W1C",1,1'h0,1,1,0);
    endfunction
endclass

// 0x14 INT_EN : RW 
class int_en_reg extends uvm_reg;
    `uvm_object_utils(int_en_reg)

    rand uvm_reg_field en;       // [1:0]

    function new(string name = "int_en_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        en = uvm_reg_field::type_id::create("en");
        en.configure(this,2,0,"RW",0,2'h0,1,1,0);
    endfunction
endclass

// 0x18 ERR_ADDR : RC (read clears)
class err_addr_reg extends uvm_reg;
    `uvm_object_utils(err_addr_reg)

    uvm_reg_field addr;          // [7:0]

    function new(string name ="err_addr_reg");
        super.new(name, 32, UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        addr = uvm_reg_field::type_id::create("addr");
        addr.configure(this,8,0,"RC",1,8'h0,1,0,0);
    endfunction
endclass
