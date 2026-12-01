module apb_slave #(parameter int unsigned WAIT_STATES = 0,parameter int unsigned OP_CYCLES   = 4  )(
    input  logic        pclk,
    input  logic        presetn,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [31:0] paddr,
    input  logic [31:0] pwdata,
    output logic [31:0] prdata,
    output logic        pready,
    output logic        pslverr,
    output logic        irq
);

    // Address map
    localparam logic [31:0] ADDR_CTRL       = 32'h0000_0000;
    localparam logic [31:0] ADDR_STATUS     = 32'h0000_0004;
    localparam logic [31:0] ADDR_DATA       = 32'h0000_0008;
    localparam logic [31:0] ADDR_ID         = 32'h0000_000C;
    localparam logic [31:0] ADDR_INT_STATUS = 32'h0000_0010;
    localparam logic [31:0] ADDR_INT_EN     = 32'h0000_0014;
    localparam logic [31:0] ADDR_ERR_ADDR   = 32'h0000_0018;
    localparam logic [31:0] ID_VALUE        = 32'h0000_AB01;

    logic        ctrl_en;
    logic [1:0]  ctrl_mode;
    logic        st_busy;
    logic        st_done;
    logic [31:0] data_reg;
    logic [1:0]  int_status;
    logic [1:0]  int_en;
    logic [7:0]  err_addr;

    logic [3:0]  wait_cnt;
    logic [7:0]  op_cnt;
    logic        addr_valid;
    logic        xfer_done;     // transfer completes on this clock edge
    logic        wr_xfer;
    logic        rd_xfer;
    logic        start_op;
    logic        op_done_evt;
    logic        err_evt;
    logic [1:0]  int_clr;

    always_comb begin
        case (paddr)
            ADDR_CTRL, ADDR_STATUS, ADDR_DATA, ADDR_ID,ADDR_INT_STATUS, ADDR_INT_EN, ADDR_ERR_ADDR : addr_valid = 1'b1;
            default : addr_valid = 1'b0;
        endcase
    end

    assign pready = (wait_cnt >= WAIT_STATES);
    assign xfer_done = psel & penable & pready;
    assign wr_xfer = xfer_done &  pwrite;
    assign rd_xfer = xfer_done & ~pwrite;
    assign pslverr = xfer_done & ~addr_valid;
    assign err_evt = pslverr;

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn)
            wait_cnt <= 4'd0;
        else if (psel && penable && !pready)
            wait_cnt <= wait_cnt + 4'd1;
        else if (xfer_done)
            wait_cnt <= 4'd0;
    end

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            ctrl_en   <= 1'b0;
            ctrl_mode <= 2'b00;
            data_reg  <= 32'h0;
            int_en    <= 2'b00;
        end
        else if (wr_xfer) begin
            case (paddr)
                ADDR_CTRL: begin
             	           	ctrl_en   <= pwdata[0];
                       	   	ctrl_mode <= pwdata[2:1];
                           end
                ADDR_DATA : data_reg <= pwdata;
                ADDR_INT_EN : int_en   <= pwdata[1:0];
                default : ;   // RO / W1C / unmapped : no effect
            endcase
        end
    end

    assign start_op = wr_xfer && (paddr == ADDR_DATA) && ctrl_en && !st_busy;
    assign op_done_evt = st_busy && (op_cnt == 8'd0);

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            st_busy <= 1'b0;
            st_done <= 1'b0;
            op_cnt  <= 8'd0;
        end
        else if (start_op) begin
            st_busy <= 1'b1;
            st_done <= 1'b0;
            op_cnt  <= OP_CYCLES - 1;
        end
        else if (st_busy) begin
            if (op_cnt == 8'd0) begin
                st_busy <= 1'b0;
                st_done <= 1'b1;
            end
            else
                op_cnt <= op_cnt - 8'd1;
        end
    end
    assign int_clr = (wr_xfer && (paddr == ADDR_INT_STATUS)) ? pwdata[1:0] : 2'b00;

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn)
            int_status <= 2'b00;
        else
            int_status <= (int_status & ~int_clr) | {err_evt, op_done_evt};
    end
    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn)
            err_addr <= 8'h00;
        else if (err_evt)
            err_addr <= paddr[7:0];
        else if (rd_xfer && (paddr == ADDR_ERR_ADDR))
            err_addr <= 8'h00;
    end
    always_comb begin
        prdata = 32'h0;
        if (psel && !pwrite) begin
            case (paddr)
                ADDR_CTRL       : prdata = {29'h0, ctrl_mode, ctrl_en};
                ADDR_STATUS     : prdata = {30'h0, st_done, st_busy};
                ADDR_DATA       : prdata = data_reg;
                ADDR_ID         : prdata = ID_VALUE;
                ADDR_INT_STATUS : prdata = {30'h0, int_status};
                ADDR_INT_EN     : prdata = {30'h0, int_en};
                ADDR_ERR_ADDR   : prdata = {24'h0, err_addr};
                default         : prdata = 32'h0;
            endcase
        end
    end
    assign irq = |(int_status & int_en);
endmodulemodule apb_slave #(parameter int unsigned WAIT_STATES = 0,parameter int unsigned OP_CYCLES   = 4  )(
    input  logic        pclk,
    input  logic        presetn,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [31:0] paddr,
    input  logic [31:0] pwdata,
    output logic [31:0] prdata,
    output logic        pready,
    output logic        pslverr,
    output logic        irq
);

    // Address map
    localparam logic [31:0] ADDR_CTRL       = 32'h0000_0000;
    localparam logic [31:0] ADDR_STATUS     = 32'h0000_0004;
    localparam logic [31:0] ADDR_DATA       = 32'h0000_0008;
    localparam logic [31:0] ADDR_ID         = 32'h0000_000C;
    localparam logic [31:0] ADDR_INT_STATUS = 32'h0000_0010;
    localparam logic [31:0] ADDR_INT_EN     = 32'h0000_0014;
    localparam logic [31:0] ADDR_ERR_ADDR   = 32'h0000_0018;
    localparam logic [31:0] ID_VALUE        = 32'h0000_AB01;

    logic        ctrl_en;
    logic [1:0]  ctrl_mode;
    logic        st_busy;
    logic        st_done;
    logic [31:0] data_reg;
    logic [1:0]  int_status;
    logic [1:0]  int_en;
    logic [7:0]  err_addr;

    logic [3:0]  wait_cnt;
    logic [7:0]  op_cnt;
    logic        addr_valid;
    logic        xfer_done;     // transfer completes on this clock edge
    logic        wr_xfer;
    logic        rd_xfer;
    logic        start_op;
    logic        op_done_evt;
    logic        err_evt;
    logic [1:0]  int_clr;

    always_comb begin
        case (paddr)
            ADDR_CTRL, ADDR_STATUS, ADDR_DATA, ADDR_ID,ADDR_INT_STATUS, ADDR_INT_EN, ADDR_ERR_ADDR : addr_valid = 1'b1;
            default : addr_valid = 1'b0;
        endcase
    end

    assign pready = (wait_cnt >= WAIT_STATES);
    assign xfer_done = psel & penable & pready;
    assign wr_xfer = xfer_done &  pwrite;
    assign rd_xfer = xfer_done & ~pwrite;
    assign pslverr = xfer_done & ~addr_valid;
    assign err_evt = pslverr;

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn)
            wait_cnt <= 4'd0;
        else if (psel && penable && !pready)
            wait_cnt <= wait_cnt + 4'd1;
        else if (xfer_done)
            wait_cnt <= 4'd0;
    end

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            ctrl_en   <= 1'b0;
            ctrl_mode <= 2'b00;
            data_reg  <= 32'h0;
            int_en    <= 2'b00;
        end
        else if (wr_xfer) begin
            case (paddr)
                ADDR_CTRL: begin
             	           	ctrl_en   <= pwdata[0];
                       	   	ctrl_mode <= pwdata[2:1];
                           end
                ADDR_DATA : data_reg <= pwdata;
                ADDR_INT_EN : int_en   <= pwdata[1:0];
                default : ;   // RO / W1C / unmapped : no effect
            endcase
        end
    end

    assign start_op = wr_xfer && (paddr == ADDR_DATA) && ctrl_en && !st_busy;
    assign op_done_evt = st_busy && (op_cnt == 8'd0);

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            st_busy <= 1'b0;
            st_done <= 1'b0;
            op_cnt  <= 8'd0;
        end
        else if (start_op) begin
            st_busy <= 1'b1;
            st_done <= 1'b0;
            op_cnt  <= OP_CYCLES - 1;
        end
        else if (st_busy) begin
            if (op_cnt == 8'd0) begin
                st_busy <= 1'b0;
                st_done <= 1'b1;
            end
            else
                op_cnt <= op_cnt - 8'd1;
        end
    end
    assign int_clr = (wr_xfer && (paddr == ADDR_INT_STATUS)) ? pwdata[1:0] : 2'b00;

    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn)
            int_status <= 2'b00;
        else
            int_status <= (int_status & ~int_clr) | {err_evt, op_done_evt};
    end
    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn)
            err_addr <= 8'h00;
        else if (err_evt)
            err_addr <= paddr[7:0];
        else if (rd_xfer && (paddr == ADDR_ERR_ADDR))
            err_addr <= 8'h00;
    end
    always_comb begin
        prdata = 32'h0;
        if (psel && !pwrite) begin
            case (paddr)
                ADDR_CTRL       : prdata = {29'h0, ctrl_mode, ctrl_en};
                ADDR_STATUS     : prdata = {30'h0, st_done, st_busy};
                ADDR_DATA       : prdata = data_reg;
                ADDR_ID         : prdata = ID_VALUE;
                ADDR_INT_STATUS : prdata = {30'h0, int_status};
                ADDR_INT_EN     : prdata = {30'h0, int_en};
                ADDR_ERR_ADDR   : prdata = {24'h0, err_addr};
                default         : prdata = 32'h0;
            endcase
        end
    end
    assign irq = |(int_status & int_en);
endmodule
