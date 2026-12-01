interface apb_intf(input logic clk,input logic rst_n);

    logic         psel;
    logic         penable;
    logic         pwrite;
    logic [31:0]  paddr;
    logic [31:0]  pwdata;
    logic [31:0]  prdata;
    logic         pready;
    logic         pslverr;
    logic         irq;

    clocking drv_cb @(posedge clk);
        default input #1step output #1;
        output psel, penable, pwrite, paddr, pwdata;
        input  prdata, pready, pslverr, irq;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input psel, penable, pwrite, paddr, pwdata, prdata, pready, pslverr, irq;
    endclocking

    // assertions
   
    setup_to_access : assert property (
        @(posedge clk) disable iff (!rst_n)
        (psel && !penable) |=> (psel && penable)
    ) else $error("APB_SVA: ACCESS phase must follow SETUP phase");

    penable_needs_psel : assert property (
        @(posedge clk) disable iff (!rst_n)
        penable |-> psel
    ) else $error("APB_SVA: PENABLE is high without PSEL");

    stable_in_access : assert property (
        @(posedge clk) disable iff (!rst_n)
        (psel && penable && !pready) |=> ($stable(paddr) && $stable(pwrite) && $stable(pwdata) && penable)
    ) else $error("APB_SVA: signals changed at wait states");

endinterface
