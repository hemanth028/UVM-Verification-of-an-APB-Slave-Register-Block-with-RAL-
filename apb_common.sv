`define NEW_COMP \
  function new(string name, uvm_component parent); \
    super.new(name,parent); \
  endfunction

`define NEW_OBJ \
  function new(string name=""); \
    super.new(name); \
  endfunction

//Register address map 
`define APB_CTRL_ADDR        32'h0000_0000
`define APB_STATUS_ADDR      32'h0000_0004
`define APB_DATA_ADDR        32'h0000_0008
`define APB_ID_ADDR          32'h0000_000C
`define APB_INT_STATUS_ADDR  32'h0000_0010
`define APB_INT_EN_ADDR      32'h0000_0014
`define APB_ERR_ADDR_ADDR    32'h0000_0018
`define APB_ID_VALUE         32'h0000_AB01

class apb_common;
    static int match;
    static int mismatch;
endclass
