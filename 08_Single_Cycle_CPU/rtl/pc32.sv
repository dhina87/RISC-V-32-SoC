`timescale 1ns/1ps
module pc32(
    input logic clk, rst,
    input logic stall, redirect, input logic [31:0] target, output logic [31:0] pc
);
    // Active-high synchronous reset. Omitted assignments retain state.
    always_ff @(posedge clk) begin
        // A redirect overrides a simultaneous stall.
        if (rst) pc <= 0;
        else if (redirect) pc <= target;
        else if (!stall) pc <= pc + 32'd4;
    end
endmodule
