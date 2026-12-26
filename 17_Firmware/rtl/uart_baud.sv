`timescale 1ns/1ps
// Independent countdown per channel. tick is a clock enable.
module uart_baud #(parameter integer DIV=217)(
    input wire clk, rst, start, active, half_first,
    output wire tick
);
    localparam integer W=$clog2(DIV);
    reg [W-1:0] count;
    assign tick=active && count==0;
    always @(posedge clk) begin
        if (rst) count<=0;
        else if (start) count<=half_first ? W'(DIV/2-1) : W'(DIV-1);
        else if (active) count<=tick ? W'(DIV-1) : count-1'b1;
    end
endmodule
