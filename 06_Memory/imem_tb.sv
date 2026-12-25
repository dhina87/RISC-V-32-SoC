`timescale 1ns/1ps
module imem_tb;
    logic [31:0] pc;
    wire [31:0] instr;
    wire fault;
    integer tests, i;
    imem dut (.*);
    task automatic fetch(input logic [31:0] p, expected, input logic bad);
        begin
            pc = p;
            #10;
            if ({fault,instr} !== {bad,expected})
                $fatal(1,"pc=%h expected fault=%b data=%h got fault=%b data=%h",
                       pc,bad,expected,fault,instr);
            tests = tests + 1;
        end
    endtask
    initial begin
        $dumpfile("imem.vcd");
        $dumpvars(0,imem_tb);
        tests=0;
        fetch(0,32'h00a00293,0);  // addi x5,x0,10
        fetch(4,32'h01400313,0);  // addi x6,x0,20
        fetch(8,32'h006283b3,0);  // add x7,x5,x6
        fetch(12,32'h00702023,0); // sw x7,0(x0)
        fetch(16,32'h00002403,0); // lw x8,0(x0)
        fetch(20,32'h0000006f,0); // jal x0,0
        for (i=6;i<64;i=i+1) fetch(i*4,32'h13,0);
        for (i=0;i<256;i=i+1) if (i%4!=0) fetch(i,0,1);
        fetch(256,0,1);
        fetch(32'h80000000,0,1);
        fetch(32'hfffffffc,0,1);
        $display("PASS imem: %0d fetches",tests);
        $finish;
    end
endmodule
