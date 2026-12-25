`timescale 1ns/1ps
module alu_decoder (
    input logic is_imm,
    input logic [2:0] funct3,
    input logic [6:0] funct7,
    output logic [3:0] alu_op,
    output logic illegal
);
    // Called only for OP and OP-IMM. Most I-type upper bits are data.
    always_comb begin
        alu_op = {1'b0, funct3};
        illegal = 0;
        if (!is_imm || funct3 == 1 || funct3 == 5) begin
            if (funct7 == 7'h20 && (funct3 == 5 || (!is_imm && funct3 == 0)))
                alu_op[3] = 1; // SRA, SRAI or SUB
            else if (funct7 != 0) begin
                illegal = 1;
                alu_op = 0;
            end
        end
    end
endmodule
