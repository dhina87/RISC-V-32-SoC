`timescale 1ns/1ps
module sequential_tb;
    logic clk, rst, d, en, stall, redirect;
    logic [31:0] data_in, target;
    wire q;
    wire [31:0] data_out, pc;
    wire [3:0] count;
    integer cycles, i;

    dff u_ff(clk, rst, d, q);
    reg32 u_reg(clk, rst, en, data_in, data_out);
    counter4 u_count(clk, rst, en, count);
    pc32 u_pc(clk, rst, stall, redirect, target, pc);

    initial clk = 0;
    always #5 clk = ~clk;

    // Drive at time zero or a falling edge. Check after nonblocking updates.
    task automatic step(
        input logic reset_in, bit_in, enable_in,
        input logic [31:0] word_in,
        input logic hold, jump,
        input logic [31:0] addr,
        input logic expected_q,
        input logic [31:0] expected_reg,
        input logic [3:0] expected_count,
        input logic [31:0] expected_pc
    );
        logic [68:0] previous_state;
        begin
            previous_state = {q,data_out,count,pc};
            rst = reset_in; d = bit_in; en = enable_in;
            data_in = word_in; stall = hold; redirect = jump; target = addr;
            #2;
            if (cycles > 0 && {q,data_out,count,pc} !== previous_state)
                $fatal(1,"State changed before rising edge, cycle %0d",cycles+1);
            @(posedge clk);
            #1;
            cycles = cycles + 1;
            if ({q,data_out,count,pc} !==
                {expected_q,expected_reg,expected_count,expected_pc}) begin
                $display("Expected q=%b reg=%h count=%h pc=%h",
                         expected_q,expected_reg,expected_count,expected_pc);
                $fatal(1,"Cycle %0d got q=%b reg=%h count=%h pc=%h",
                        cycles,q,data_out,count,pc);
            end
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0,sequential_tb);
        cycles = 0;
        // rst,d,en,data,stall,redirect,target, expected q,reg,count,pc
        step(1,1,1,99, 1,1,64,  0,0,0,0);
        step(0,1,1,42, 0,0,0,   1,42,1,4);
        step(0,0,0,99, 1,0,0,   0,42,1,4);
        step(0,1,1,99, 0,1,64,  1,99,2,64);
        step(0,0,0,11, 1,1,128, 0,99,2,128);
        step(0,1,0,11, 0,0,0,   1,99,2,132);
        step(0,1,1,11, 0,1,32'hffff_fffc, 1,11,3,32'hffff_fffc);
        step(0,0,0,0,  0,0,0,   0,11,3,0);
        step(1,1,1,55, 0,1,16,  0,0,0,0);
        // Two full counter wraps, PC increments independently.
        for (i=1;i<=32;i=i+1)
            step(0,i[0],1,i,0,0,0, i[0],i,i[3:0],4*i);
        step(1,0,0,0,1,0,0, 0,0,0,0);
        $display("PASS: %0d cycles, all four modules",cycles);
        $finish;
    end
endmodule
