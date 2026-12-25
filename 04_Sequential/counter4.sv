`timescale 1ns/1ps
module counter4(
    input logic clk, rst,
    input logic en, output logic [3:0] count
);
    // Active-high synchronous reset. Omitted assignments retain state.
    always_ff @(posedge clk) begin
        if (rst) count <= 0;
        else if (en) count <= count + 4'd1;
    end
endmodule
