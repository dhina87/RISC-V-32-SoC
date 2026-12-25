`timescale 1ns/1ps
// Free-running bench for other ROM images. No hard-coded expected values.
module trace_tb;
    logic clk=0, rst=1;
    wire [31:0] pc_if,pc_id,pc_ex,pc_mem,pc_wb,wb_data,store_addr,store_data,trap_pc;
    wire [4:0] wb_rd;
    wire [3:0] cause;
    wire [1:0] forward_a,forward_b;
    wire valid_id,valid_ex,valid_mem,retire,wb_we,stall,flush,trap,store_commit;
    integer limit,cycle;
    rv32i_pipe dut(.*);
    always #5 clk=~clk;
    initial begin
        $dumpfile("trace.vcd"); $dumpvars(1,trace_tb); $dumpvars(1,dut);
        if (!$value$plusargs("cycles=%d",limit)) limit=100;
        @(negedge clk); rst=0;
        for(cycle=1;cycle<=limit;cycle=cycle+1) begin
            @(posedge clk);
            if (retire) $display("cycle=%0d WB pc=%h we=%b rd=%0d data=%h",cycle,pc_wb,wb_we,wb_rd,wb_data);
            if (store_commit) $display("cycle=%0d MEM addr=%h data=%h",cycle,store_addr,store_data);
            #1;
            if (trap) begin
                $display("HALT pc=%h cause=%0d",trap_pc,cause);
                $finish;
            end
        end
        $finish;
    end
endmodule
