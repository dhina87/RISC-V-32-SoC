`timescale 1ns/1ps
module regfile32_tb;
    logic clk, rst, we;
    logic [4:0] rs1, rs2, rd;
    logic [31:0] wd;
    wire [31:0] rd1, rd2;
    logic [31:0] model [0:31];
    logic [31:0] seed;
    integer cycles, checks, i, j;

    regfile32 dut (.*);
    initial clk = 0;
    always #5 clk = ~clk;

    function automatic [31:0] next_word(input logic [31:0] v);
        logic [31:0] t;
        begin
            t = v ^ (v << 13);
            t = t ^ (t >> 17);
            next_word = t ^ (t << 5);
        end
    endfunction

    task automatic check_ports(input logic after_edge);
        begin
            if (rd1 !== model[rs1] || rd2 !== model[rs2]) begin
                $display("Cycle %0d after_edge=%b rst=%b we=%b rd=%d wd=%h",
                         cycles+1,after_edge,rst,we,rd,wd);
                $fatal(1,"x%0d got %h expected %h | x%0d got %h expected %h",
                       rs1,rd1,model[rs1],rs2,rd2,model[rs2]);
            end
            checks = checks + 1;
        end
    endtask

    // Drive at time zero or a falling edge. Check old data before the
    // rising edge, then check new data after nonblocking assignments settle.
    task automatic step(input logic reset, write_en,
                        input logic [4:0] dest, input logic [31:0] value,
                        input logic [4:0] src1, src2);
        integer n;
        begin
            rst = reset; we = write_en; rd = dest; wd = value;
            rs1 = src1; rs2 = src2;
            #2;
            if (cycles != 0) check_ports(0);
            @(posedge clk);
            if (rst)
                for (n=0; n<32; n=n+1) model[n] = 0;
            else if (we)
                model[rd] = wd;
            model[0] = 0;
            #1;
            check_ports(1);
            cycles = cycles + 1;
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0,regfile32_tb);
        cycles = 0; checks = 0;
        // reset, write enable, destination, write data, source 1, source 2
        step(1,1,5,99,5,0);
        step(0,1,5,10,5,0);
        step(0,1,6,20,5,6);
        step(0,1,7,30,5,6);
        step(0,1,0,32'hdeadbeef,0,7);
        step(0,0,7,99,7,7);
        step(0,1,7,42,7,7);
        step(1,1,7,55,5,7);

        // Unique values expose swapped addresses or aliasing.
        for (i=0;i<32;i=i+1)
            step(0,1,i[4:0],32'ha5000000+i,i[4:0],31-i[4:0]);
        for (i=0;i<32;i=i+1)
            for (j=0;j<32;j=j+1)
                step(0,0,0,0,i[4:0],j[4:0]);
        $display("PASS all 1024 ordered read-address pairs");

        seed = 32'h12345678;
        for (i=0;i<2000;i=i+1) begin
            seed = next_word(seed);
            step(0,seed[15],seed[14:10],next_word(seed),
                 seed[9:5],seed[4:0]);
            seed = next_word(seed);
        end
        // Audit every register before and after a reset with write enabled.
        for (i=0;i<32;i=i+1)
            step(0,0,0,0,i[4:0],31-i[4:0]);
        step(1,1,31,32'hffffffff,31,1);
        for (i=0;i<32;i=i+1)
            step(0,0,0,0,i[4:0],31-i[4:0]);
        $display("PASS regfile32: %0d cycles, %0d dual-port checks",cycles,checks);
        $finish;
    end
endmodule
