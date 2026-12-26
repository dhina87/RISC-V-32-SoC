`timescale 1ns/1ps
module uart_rx #(parameter integer DIV=217)(
    input wire clk,rst,rx,
    output reg [7:0] data,
    output reg valid,frame_error,
    output wire busy
);
    (* async_reg = "true" *) reg meta,sync_rx;
    always @(posedge clk) begin
        if (rst) begin meta<=1; sync_rx<=1; end
        else begin meta<=rx; sync_rx<=meta; end
    end
    localparam [2:0] IDLE=0,START=1,BITS=2,STOP=3,WAIT_HIGH=4;
    reg [2:0] state,idx;
    reg [7:0] shift;
    wire tick;
    wire detect=state==IDLE && !sync_rx;
    assign busy=state!=IDLE;
    uart_baud #(.DIV(DIV)) timer(clk,rst,detect,busy,1'b1,tick);
    always @(posedge clk) begin
        valid<=0;
        frame_error<=0;
        if (rst) begin
            state<=IDLE; data<=0; shift<=0; idx<=0;
        end else case (state)
            IDLE: if (detect) state<=START;
            START: if (tick) begin
                state<=sync_rx ? IDLE : BITS;
                idx<=0;
            end
            BITS: if (tick) begin
                shift[idx]<=sync_rx;
                if (idx==7) state<=STOP;
                else idx<=idx+1'b1;
            end
            STOP: if (tick) begin
                if (sync_rx) begin
                    data<=shift; valid<=1; state<=IDLE;
                end else begin
                    frame_error<=1; state<=WAIT_HIGH;
                end
            end
            WAIT_HIGH: if (sync_rx) state<=IDLE;
            default: state<=IDLE;
        endcase
    end
endmodule
