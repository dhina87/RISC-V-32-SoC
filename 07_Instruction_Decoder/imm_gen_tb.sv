`timescale 1ns/1ps
module imm_gen_tb;
    logic [31:7] bits;
    logic [2:0] imm_sel;
    wire [31:0] imm;
    integer i,tests;
    imm_gen dut(.*);
    task automatic check(input logic [2:0] fmt, input logic [31:0] word, expected);
        begin
            bits=word[31:7]; imm_sel=fmt; #1;
            if (imm!==expected) $fatal(1,"fmt=%d word=%h got=%h expected=%h",fmt,word,imm,expected);
            tests=tests+1;
        end
    endtask
    task automatic upper_jump(input integer x);
        begin
            check(4,x<<12,x<<12);
            check(5,((x & 'h80000)<<12) | ((x & 'h3ff)<<21) |
                    ((x & 'h400)<<10) | ((x & 'h7f800)<<1) | 'h6f,2*x);
        end
    endtask
    initial begin
        $dumpfile("imm_gen.vcd"); $dumpvars(0,imm_gen_tb);
        tests=0;
        check(0,'1,0); check(6,'1,0); check(7,'1,0);
        for(i=-2048;i<2048;i=i+1) begin
            check(1,(i<<20)|'h13,i);
            check(2,((i & 'hfe0)<<20)|((i & 31)<<7)|'h23,i);
            check(3,((i & 'h800)<<20)|((i & 'h400)>>3)|
                  ((i & 'h3f0)<<21)|((i & 15)<<8)|'h63,2*i);
        end
        upper_jump(-524288); upper_jump(524287); upper_jump(-1); upper_jump(0);
        for(i=0;i<19;i=i+1) begin upper_jump(1<<i); upper_jump(-(1<<i)); end
        $display("PASS imm_gen %0d",tests); $finish;
    end
endmodule
