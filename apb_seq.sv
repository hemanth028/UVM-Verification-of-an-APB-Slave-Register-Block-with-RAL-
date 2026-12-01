class base_seq extends uvm_sequence #(apb_tx);

    `uvm_object_utils(base_seq)
    `NEW_OBJ

    int count;

    task pre_body();
        `uvm_info("BASE_SEQ","Starting of sequence_lib",UVM_HIGH)
    endtask

    task post_body();
        `uvm_info("BASE_SEQ","Ending of sequence_lib",UVM_HIGH)
    endtask

    task apb_write(bit [31:0] a_addr, bit [31:0] a_data);
        `uvm_do_with(req,
        {
            req.pwrite == 1'b1;
            req.paddr  == a_addr;
            req.pwdata == a_data;
        })
    endtask

    task apb_read(bit [31:0] a_addr, output bit [31:0] a_data, output bit a_err);
        `uvm_do_with(req,
        {
            req.pwrite == 1'b0;
            req.paddr  == a_addr;
            req.pwdata == 32'h0;
        })
        a_data = req.prdata;     
        a_err  = req.pslverr;
    endtask

   
    task get_count();
        if(!(uvm_config_db#(int)::get(null,"*","count",count))) begin
            count = 1;
            `uvm_info("APB_SEQ","count not set, using 1",UVM_HIGH)
        end
        else
            `uvm_info("APB_SEQ",$sformatf("count=%0d",count),UVM_HIGH)
    endtask

endclass

class seq_wr_rd extends base_seq;
    `uvm_object_utils(seq_wr_rd)
    `NEW_OBJ

    task body();
        bit [31:0] rdata;
        bit        err;
        get_count();

        repeat(count) begin
            apb_write(`APB_DATA_ADDR, $urandom);
            apb_read (`APB_DATA_ADDR, rdata, err);
        end
    endtask
endclass

class seq_reset_rd extends base_seq;
    `uvm_object_utils(seq_reset_rd)
    `NEW_OBJ

    task body();
        bit [31:0] rdata;
        bit        err;
        bit [31:0] regs[7] = '{`APB_CTRL_ADDR, `APB_STATUS_ADDR, `APB_DATA_ADDR, `APB_ID_ADDR,
                               `APB_INT_STATUS_ADDR, `APB_INT_EN_ADDR, `APB_ERR_ADDR_ADDR};

        foreach(regs[i])
            apb_read(regs[i], rdata, err);
    endtask
endclass

class seq_rw_all extends base_seq;
    `uvm_object_utils(seq_rw_all)
    `NEW_OBJ

    task body();
        bit [31:0] rdata;
        bit        err;
        bit [31:0] regs[3] = '{`APB_CTRL_ADDR, `APB_DATA_ADDR, `APB_INT_EN_ADDR};
        get_count();

        repeat(count) begin
            foreach(regs[i]) begin
                apb_write(regs[i], $urandom);
                apb_read (regs[i], rdata, err);
            end
            apb_write(`APB_ID_ADDR, $urandom);
            apb_read (`APB_ID_ADDR, rdata, err);
        end
    endtask
endclass

class seq_err extends base_seq;
    `uvm_object_utils(seq_err)
    `NEW_OBJ

    task body();
        bit [31:0] rdata;
        bit        err;
        bit [31:0] bad[4] = '{32'h0000_001C, 32'h0000_0100, 32'h0000_0002, 32'hFFFF_FFFC};

        foreach(bad[i]) begin
            apb_write(bad[i], $urandom);
            apb_read (bad[i], rdata, err);
        end

        apb_read(`APB_ERR_ADDR_ADDR, rdata, err);
        if(rdata !== 32'h0000_00FC)
            `uvm_error("SEQ_ERR",$sformatf("ERR_ADDR exp=0xFC act=0x%0h",rdata))
        apb_read(`APB_ERR_ADDR_ADDR, rdata, err);
        if(rdata !== 32'h0)
            `uvm_error("SEQ_ERR",$sformatf("ERR_ADDR not cleared on read, act=0x%0h",rdata))

        apb_read (`APB_INT_STATUS_ADDR, rdata, err);
        if(rdata[1] !== 1'b1) `uvm_error("SEQ_ERR","INT_STATUS.err_int not set")
        apb_write(`APB_INT_STATUS_ADDR, 32'h2);
        apb_read (`APB_INT_STATUS_ADDR, rdata, err);
        if(rdata[1] !== 1'b0) `uvm_error("SEQ_ERR","INT_STATUS.err_int not cleared by W1C")
    endtask
endclass

class seq_op extends base_seq;
    `uvm_object_utils(seq_op)
    `NEW_OBJ

    task body();
        bit [31:0] rdata;
        bit        err;

        apb_write(`APB_CTRL_ADDR, 32'h1);           // enable
        apb_write(`APB_DATA_ADDR, 32'hA5A5_5A5A);   // start operation

        repeat(20) begin
            apb_read(`APB_STATUS_ADDR, rdata, err);
            if(rdata[1]) break;                     // done
        end
        if(rdata[1] !== 1'b1)
            `uvm_error("SEQ_OP","STATUS.done never set")

        apb_read (`APB_INT_STATUS_ADDR, rdata, err);
        if(rdata[0] !== 1'b1)
            `uvm_error("SEQ_OP","INT_STATUS.done_int not set")

        apb_write(`APB_INT_STATUS_ADDR, 32'h1);     // W1C
        apb_read (`APB_INT_STATUS_ADDR, rdata, err);
        if(rdata[0] !== 1'b0)
            `uvm_error("SEQ_OP","INT_STATUS.done_int not cleared by W1C")
    endtask
endclass
