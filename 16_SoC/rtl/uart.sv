`timescale 1ns/1ps
module uart #(parameter integer CLK_HZ=25000000, BAUD=115200)(
    input wire clk,rst,tx_valid,rx,
    input wire [7:0] tx_data,
    output wire tx,tx_ready,tx_busy,tx_done,
    output wire [7:0] rx_data,
    output wire rx_valid,rx_busy,frame_error
);
    localparam integer DIV=(CLK_HZ+BAUD/2)/BAUD;
    uart_tx #(.DIV(DIV)) sender(clk,rst,tx_valid,tx_data,tx_ready,tx_busy,tx,tx_done);
    uart_rx #(.DIV(DIV)) receiver(clk,rst,rx,rx_data,rx_valid,frame_error,rx_busy);
endmodule
