`timescale 1ns/1ps
module alu_decoder_tb;
    logic is_imm;
    logic [2:0] funct3;
    logic [6:0] funct7;
    wire [3:0] alu_op;
    wire illegal;
    integer i;
    logic [4:0] expected;
    alu_decoder dut(.*);
    initial begin
        $dumpfile("alu_decoder.vcd"); $dumpvars(0,alu_decoder_tb);
        for(i=0;i<2048;i=i+1) begin
            {is_imm,funct3,funct7}=i[10:0]; #1;
            expected=5'h10;
            case (funct3)
                0: if (is_imm || funct7==0) expected=0;
                   else if (funct7==32) expected=8;
                1: if (funct7==0) expected=1;
                5: if (funct7==0) expected=5;
                   else if (funct7==32) expected=13;
                default: if (is_imm || funct7==0) expected={2'b0,funct3};
            endcase
            if ({illegal,alu_op}!==expected) $fatal(1,"ALU decode mismatch vector %h",i);
        end
        $display("PASS alu_decoder %0d",i); $finish;
    end
endmodule
