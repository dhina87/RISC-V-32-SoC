`timescale 1ns/1ps
module dmem_tb;
    logic clk, valid, store;
    logic [2:0] funct3;
    logic [31:0] addr, wdata;
    wire [31:0] rdata;
    wire fault;
    logic [7:0] model [0:255];
    integer tests, i, f;
    dmem dut (.*);
    initial clk=0;
    always #5 clk=~clk;

    // Independent byte-addressed reference. Drive at t=0 or falling edge.
    task automatic access_mem(input logic en, wr, input logic [2:0] fn,
                              input logic [31:0] a, value);
        integer size, k;
        logic bad;
        logic [31:0] expected;
        begin
            valid=en; store=wr; funct3=fn; addr=a; wdata=value;
            size=0;
            case (fn)
                0: size=1;
                1: size=2;
                2: size=4;
                4: if (!wr) size=1;
                5: if (!wr) size=2;
                default: size=0;
            endcase
            bad=0;
            if (en) begin
                if (size==0 || a>=256) bad=1;
                else bad=(a%size)!=0;
            end
            expected=0;
            if (en && !wr && !bad) begin
                for (k=0;k<size;k=k+1) expected[8*k +: 8]=model[a+k];
                if (fn==0 && expected[7]) expected[31:8]='1;
                if (fn==1 && expected[15]) expected[31:16]='1;
            end
            #2;
            if ({fault,rdata} !== {bad,expected})
                $fatal(1,"test=%0d wr=%b fn=%b addr=%h expected fault=%b data=%h got %b %h",
                       tests,wr,fn,a,bad,expected,fault,rdata);
            @(posedge clk);
            if (en && wr && !bad)
                for (k=0;k<size;k=k+1) model[a+k]=value[8*k +: 8];
            tests=tests+1;
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("dmem.vcd");
        $dumpvars(0,dmem_tb);
        tests=0;
        access_mem(1,1,2,0,32'h80017f80);
        access_mem(1,0,0,0,0); // LB
        access_mem(1,0,4,0,0); // LBU
        access_mem(1,0,1,2,0); // LH
        access_mem(1,0,5,2,0); // LHU
        access_mem(1,0,2,0,0); // LW
        access_mem(1,1,0,1,32'haa);
        access_mem(1,1,1,2,32'h1234);
        access_mem(1,0,2,0,0);
        access_mem(1,1,2,1,32'hffffffff);
        access_mem(1,0,2,0,0);
        access_mem(0,1,2,0,0);
        access_mem(1,0,2,0,0);
        // Initialize all bytes before sweeping load addresses.
        for (i=0;i<256;i=i+4) access_mem(1,1,2,i,32'h807fff00 ^ i);
        for (i=0;i<256;i=i+1) begin
            for (f=0;f<8;f=f+1) begin
                access_mem(1,0,f[2:0],i,0);
                access_mem(1,1,f[2:0],i,32'hdeadbeef ^ (i*257) ^ f);
                // Check all lanes, including untouched neighbors.
                access_mem(1,0,2,i & 32'hfffffffc,0);
            end
        end
        for (f=0;f<8;f=f+1) begin
            access_mem(1,1,f[2:0],256,0);
            access_mem(1,0,f[2:0],256,0);
            access_mem(1,1,f[2:0],32'hfffffffc,0);
            access_mem(1,0,f[2:0],32'hfffffffc,0);
        end
        for (i=0;i<256;i=i+4) access_mem(1,0,2,i,0);
        $display("PASS dmem: %0d transactions",tests);
        $finish;
    end
endmodule
