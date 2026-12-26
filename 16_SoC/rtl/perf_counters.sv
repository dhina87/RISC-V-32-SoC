`timescale 1ns/1ps
module perf_counters(
    input logic clk,rst,active,retire,stall,flush,
    input logic ex_branch,ex_taken,ex_load,ex_store,
    input logic [1:0] ex_forwarded,
    output logic [63:0] cycles_count,instret_count,stall_count,flush_count,
        branch_count,taken_count,load_count,store_count,forward_count
);
    // Carry classification through MEM and WB. Only count at retirement.
    logic [5:0] mem_events, wb_events;
    always_ff @(posedge clk) begin
        if (rst) begin
            mem_events<=0; wb_events<=0;
            cycles_count<=0; instret_count<=0; stall_count<=0; flush_count<=0;
            branch_count<=0; taken_count<=0; load_count<=0; store_count<=0; forward_count<=0;
        end else if (active) begin
            mem_events<={ex_branch,ex_taken,ex_load,ex_store,ex_forwarded};
            wb_events<=mem_events;
            cycles_count<=cycles_count+1;
            if (stall) stall_count<=stall_count+1;
            if (flush) flush_count<=flush_count+1;
            if (retire) begin
                instret_count<=instret_count+1;
                if (wb_events[5]) branch_count<=branch_count+1;
                if (wb_events[4]) taken_count<=taken_count+1;
                if (wb_events[3]) load_count<=load_count+1;
                if (wb_events[2]) store_count<=store_count+1;
                forward_count<=forward_count+{62'b0,wb_events[1:0]};
            end
        end
    end
endmodule
