`timescale 1ns/1ps
module imm_gen (
    input logic [31:7] bits, // connect instr[31:7]
    input logic [2:0] imm_sel,
    output logic [31:0] imm
);
    always_comb begin
        case (imm_sel)
            1: imm = {{20{bits[31]}}, bits[31:20]}; // I
            2: imm = {{20{bits[31]}}, bits[31:25], bits[11:7]}; // S
            3: imm = {{19{bits[31]}}, bits[31], bits[7],
                      bits[30:25], bits[11:8], 1'b0}; // B
            4: imm = {bits[31:12], 12'b0}; // U
            5: imm = {{11{bits[31]}}, bits[31], bits[19:12],
                      bits[20], bits[30:21], 1'b0}; // J
            default: imm = 0; // R or unused
        endcase
    end
endmodule
