`timescale 1ns/1ps
module main_decoder (
    input logic [31:0] instr,
    output logic [4:0] rs1, rs2, rd,
    output logic [2:0] funct3, imm_sel,
    output logic [3:0] alu_op,
    output logic [1:0] a_sel, wb_sel,
    output logic use_imm, reg_write, mem_valid, mem_store,
    output logic branch, jump, jalr, fence, ecall, ebreak, illegal
);
    localparam logic [2:0] I=1, S=2, B=3, U=4, J=5;
    localparam logic [1:0] PC=1, ZERO=2, MEM=1, LINK=2;
    wire [6:0] opcode = instr[6:0];
    wire [3:0] arith_op;
    wire bad_arith;
    assign rs1=instr[19:15];
    assign rs2=instr[24:20];
    assign rd=instr[11:7];
    assign funct3=instr[14:12];

    alu_decoder alu_ctrl(.is_imm(opcode==7'h13), .funct3(funct3),
        .funct7(instr[31:25]), .alu_op(arith_op), .illegal(bad_arith));

    // Defaults: rs1 + rs2, ALU writeback selected, all enables off.
    always_comb begin
        imm_sel=0; alu_op=0; a_sel=0; wb_sel=0; use_imm=0;
        reg_write=0; mem_valid=0; mem_store=0;
        branch=0; jump=0; jalr=0; fence=0; ecall=0; ebreak=0; illegal=0;
        case (opcode)
            7'h33,7'h13: begin
                if (bad_arith) illegal=1;
                else begin
                    reg_write=1; alu_op=arith_op;
                    if (opcode==7'h13) begin use_imm=1; imm_sel=I; end
                end
            end
            7'h03: case (funct3)
                0,1,2,4,5: begin
                    imm_sel=I; use_imm=1; mem_valid=1; reg_write=1; wb_sel=MEM;
                end
                default: illegal=1;
            endcase
            7'h23: case (funct3)
                0,1,2: begin imm_sel=S; use_imm=1; mem_valid=1; mem_store=1; end
                default: illegal=1;
            endcase
            7'h63: case (funct3)
                0,1,4,5,6,7: begin imm_sel=B; a_sel=PC; use_imm=1; branch=1; end
                default: illegal=1;
            endcase
            7'h37: begin imm_sel=U; use_imm=1; a_sel=ZERO; reg_write=1; end
            7'h17: begin imm_sel=U; use_imm=1; a_sel=PC; reg_write=1; end
            7'h6f: begin
                imm_sel=J; a_sel=PC; use_imm=1; jump=1; reg_write=1; wb_sel=LINK;
            end
            7'h67: begin
                if (funct3!=0) illegal=1;
                else begin
                    imm_sel=I; use_imm=1; jump=1; jalr=1; reg_write=1; wb_sel=LINK;
                end
            end
            7'h0f: begin
                if (funct3==0) fence=1;
                else illegal=1;
            end
            7'h73: case (instr)
                32'h00000073: ecall=1;
                32'h00100073: ebreak=1;
                default: illegal=1;
            endcase
            default: illegal=1;
        endcase
    end
endmodule
