`timescale 1ns/1ps
module rv32i_top (
    input logic clk, rst,
    output logic [31:0] pc, instr, addr, store_data, load_data, wb_data,
    output logic [4:0] rd,
    output logic [2:0] funct3,
    output logic mem_valid, mem_store, store_commit, wb_we, trap,
    output logic [3:0] cause
);
    logic fetch_fault, data_fault;
    imem u_imem(.pc(pc),.instr(instr),.fault(fetch_fault));
    rv32i_core cpu(.*);
    dmem u_dmem(.clk(clk),.valid(mem_valid),.store(mem_store),
        .funct3(funct3),.addr(addr),.wdata(store_data),
        .rdata(load_data),.fault(data_fault));
    assign store_commit = mem_store && !data_fault;
endmodule
