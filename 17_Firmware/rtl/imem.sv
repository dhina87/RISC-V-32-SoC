`timescale 1ns/1ps
module imem (
    input logic [31:0] pc,
    output logic [31:0] instr,
    output logic fault
);
    // 256 words. PC is a byte address. No compressed instructions.
    logic [31:0] rom [0:255];
    initial $readmemh("program.hex", rom);
    assign fault = (pc[31:10] != 0) || (pc[1:0] != 0);
    assign instr = fault ? 32'b0 : rom[pc[9:2]];
endmodule
