`timescale 1ns/1ps
module regfile32 (
    input  logic        clk, rst, we,
    input  logic [4:0]  rs1, rs2, rd,
    input  logic [31:0] wd,
    output logic [31:0] rd1, rd2
);
    // x0 is constant. Only x1 through x31 need storage.
    logic [31:0] regs [1:31];
    integer i;

    always_ff @(posedge clk) begin
        if (rst) begin
            for (i = 1; i < 32; i = i + 1)
                regs[i] <= 32'b0;
        end else if (we && rd != 0) begin
            regs[rd] <= wd;
        end
    end

    // Independent asynchronous reads, with no write-through bypass.
    assign rd1 = (rs1 == 0) ? 32'b0 : regs[rs1];
    assign rd2 = (rs2 == 0) ? 32'b0 : regs[rs2];
endmodule
