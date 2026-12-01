class apb_sbd extends uvm_scoreboard;
    `uvm_component_utils(apb_sbd)
    uvm_analysis_imp #(apb_tx, apb_sbd) ap_imp;

    `NEW_COMP
    bit [31:0] ctrl_value;
    bit [31:0] data_value;
    bit [31:0] int_en_value;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp =new("ap_imp", this);
    endfunction
    
	function void compare(string name, bit [31:0] expected, bit [31:0] actual);
        if(expected === actual) begin
            apb_common::match++;
        end
        else begin
            apb_common::mismatch++;
            `uvm_error("APB_SBD",$sformatf("%s is wrong : expected=0x%08h actual=0x%08h",name,expected,actual))
        end
    endfunction

    function void write(apb_tx t);
        bit wrong_address;

        case(t.paddr)
            `APB_CTRL_ADDR, `APB_STATUS_ADDR, `APB_DATA_ADDR, `APB_ID_ADDR,
            `APB_INT_STATUS_ADDR, `APB_INT_EN_ADDR, `APB_ERR_ADDR_ADDR : wrong_address = 0;
            default : wrong_address = 1;
        endcase

        compare("PSLVERR", wrong_address, t.pslverr);

        if(t.pwrite == 1) begin
            case(t.paddr)
                `APB_CTRL_ADDR   : ctrl_value   = t.pwdata & 32'h7;   // CTRL has 3 bits
                `APB_DATA_ADDR   : data_value   = t.pwdata;
                `APB_INT_EN_ADDR : int_en_value = t.pwdata & 32'h3;   // INT_EN has 2 bits
                default          : ;
            endcase
        end
        else begin
            if(wrong_address)
                compare("Read data of wrong address", 32'h0, t.prdata);
            else begin
                case(t.paddr)
                    `APB_CTRL_ADDR   : compare("CTRL",   ctrl_value,   t.prdata);
                    `APB_DATA_ADDR   : compare("DATA",   data_value,   t.prdata);
                    `APB_INT_EN_ADDR : compare("INT_EN", int_en_value, t.prdata);
                    `APB_ID_ADDR     : compare("ID",     `APB_ID_VALUE, t.prdata);
                    default          : ;   
                endcase
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("APB_SBD",$sformatf("Checks passed=%0d failed=%0d",
                  apb_common::match, apb_common::mismatch),UVM_LOW)
    endfunction
endclass
