`timescale 1ns/1ps
module reg32(
    input logic clk, rst,
    input logic en, input logic [31:0] d, output logic [31:0] q
);
    // Active-high synchronous reset. Omitted assignments retain state.
    always_ff @(posedge clk) begin
        if (rst) q <= 0;
        else if (en) q <= d;
    end
endmodule
