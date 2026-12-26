`timescale 1ns/1ps
module imem (
    input logic [31:0] pc,
    output logic [31:0] instr,
    output logic fault
);
    // 64 words. PC is a byte address. No compressed instructions.
    logic [31:0] rom [0:63];
    initial $readmemh("program.hex", rom);
    assign fault = (pc[31:8] != 0) || (pc[1:0] != 0);
    assign instr = fault ? 32'b0 : rom[pc[7:2]];
endmodule
