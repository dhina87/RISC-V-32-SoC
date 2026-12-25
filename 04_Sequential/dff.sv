`timescale 1ns/1ps
module dff(
    input logic clk, rst,
    input logic d, output logic q
);
    // Active-high synchronous reset. Omitted assignments retain state.
    always_ff @(posedge clk) begin
        q <= rst ? 1'b0 : d;
    end
endmodule
