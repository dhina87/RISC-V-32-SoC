`timescale 1ns/1ps
// Single-cycle core. Both memory interfaces require combinational responses.
module rv32i_core (
    input logic clk, rst,
    output logic [31:0] pc,
    input logic [31:0] instr,
    input logic fetch_fault,
    output logic mem_valid, mem_store,
    output logic [2:0] funct3,
    output logic [31:0] addr, store_data,
    input logic [31:0] load_data,
    input logic data_fault,
    output logic trap,
    output logic [3:0] cause,
    output logic wb_we,
    output logic [4:0] rd,
    output logic [31:0] wb_data
);
    logic [4:0] rs1, rs2;
    logic [2:0] imm_sel;
    logic [3:0] alu_op;
    logic [1:0] a_sel, wb_sel;
    logic use_imm, reg_write, request, store, branch, jump, jalr;
    logic unused_fence, ecall, ebreak, illegal, bad_op, taken;
    logic unused_z, unused_n, unused_c, unused_b, unused_v;
    logic [31:0] r1, r2, imm, a, b, target;
    logic redirect, bad_target, decode_fault;

    main_decoder dec(.instr(instr),.rs1(rs1),.rs2(rs2),.rd(rd),.funct3(funct3),
        .imm_sel(imm_sel),.alu_op(alu_op),.a_sel(a_sel),.wb_sel(wb_sel),
        .use_imm(use_imm),.reg_write(reg_write),.mem_valid(request),.mem_store(store),
        .branch(branch),.jump(jump),.jalr(jalr),.fence(unused_fence),
        .ecall(ecall),.ebreak(ebreak),.illegal(illegal));
    imm_gen ig(.bits(instr[31:7]),.imm_sel(imm_sel),.imm(imm));
    regfile32 rf(.clk(clk),.rst(rst),.we(wb_we),.rs1(rs1),.rs2(rs2),
        .rd(rd),.wd(wb_data),.rd1(r1),.rd2(r2));

    // AUIPC, JAL and branches use PC. LUI adds the U immediate to zero.
    assign a = (a_sel==1) ? pc : (a_sel==2) ? 32'b0 : r1;
    assign b = use_imm ? imm : r2;
    alu32 alu(.a(a),.b(b),.op(alu_op),.result(addr),.zero(unused_z),
        .negative(unused_n),.carry(unused_c),.borrow(unused_b),
        .overflow(unused_v),.invalid(bad_op));

    // Compare original register values while the ALU computes PC + offset.
    branch_unit cmp(.branch(branch),.funct3(funct3),.a(r1),.b(r2),.taken(taken));
    assign redirect = jump || taken;
    assign target = jalr ? (addr & 32'hffff_fffe) : addr;
    assign bad_target = redirect && (target[1:0]!=0);
    assign decode_fault = illegal || bad_op;

    // Do not feed data_fault back into the request. dmem rejects faulting writes.
    assign mem_valid = request && !rst && !fetch_fault && !decode_fault;
    assign mem_store = mem_valid && store;
    assign store_data = r2;

    // Educational halt-on-trap policy. Cause is meaningful only when trap=1.
    // There are no outstanding accesses, so FENCE simply retires.
    assign trap = !rst && (fetch_fault || decode_fault || bad_target ||
                            ebreak || ecall || (mem_valid && data_fault));
    assign cause = !trap ? 4'd0 :
                   fetch_fault ? 4'd1 : decode_fault ? 4'd2 :
                   bad_target ? 4'd0 : ebreak ? 4'd3 : ecall ? 4'd11 :
                   store ? ((addr[31:8]!=0) ? 4'd7 : 4'd6) :
                           ((addr[31:8]!=0) ? 4'd5 : 4'd4);
    pc32 pcreg(.clk(clk),.rst(rst),.stall(trap),
        .redirect(redirect && !trap),.target(target),.pc(pc));
    assign wb_data = (wb_sel==1) ? load_data : (wb_sel==2) ? pc+32'd4 : addr;
    assign wb_we = reg_write && rd!=0 && !rst && !trap;
endmodule
