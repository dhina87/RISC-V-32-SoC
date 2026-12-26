`timescale 1ns/1ps
module uart_tx #(parameter integer DIV=217)(
    input wire clk,rst,valid,
    input wire [7:0] data,
    output wire ready,busy,tx,
    output reg done
);
    reg [9:0] frame;
    reg [3:0] left;
    wire tick;
    assign busy=left!=0;
    assign ready=!busy && !rst;
    wire accept=valid && ready;
    assign tx=frame[0];
    uart_baud #(.DIV(DIV)) timer(clk,rst,accept,busy,1'b0,tick);
    always @(posedge clk) begin
        done<=0;
        if (rst) begin
            frame<='1;
            left<=0;
        end else if (accept) begin
            frame<={1'b1,data,1'b0};
            left<=10;
        end else if (tick) begin
            frame<={1'b1,frame[9:1]};
            left<=left-1'b1;
            done<=left==1;
        end
    end
endmodule
