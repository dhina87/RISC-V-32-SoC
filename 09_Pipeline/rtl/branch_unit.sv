`timescale 1ns/1ps
module branch_unit (
    input logic branch,
    input logic [2:0] funct3,
    input logic [31:0] a, b,
    output logic taken
);
    always_comb begin
        case (funct3)
            0: taken = branch && (a == b); // BEQ
            1: taken = branch && (a != b); // BNE
            4: taken = branch && ($signed(a) < $signed(b)); // BLT
            5: taken = branch && ($signed(a) >= $signed(b)); // BGE
            6: taken = branch && (a < b); // BLTU
            7: taken = branch && (a >= b); // BGEU
            default: taken = 0;
        endcase
    end
endmodule
