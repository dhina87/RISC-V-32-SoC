`timescale 1ns/1ps
module dmem (
    input logic clk, valid, store,
    input logic [2:0] funct3,
    input logic [31:0] addr, wdata,
    output logic [31:0] rdata,
    output logic fault
);
    // Four byte lanes per word. RAM has no reset. Initialize before reading.
    logic [31:0] ram [0:63];
    logic [31:0] shifted, aligned;
    logic [3:0] mask;
    logic [4:0] offset;
    assign offset = {addr[1:0],3'b000};
    assign shifted = ram[addr[7:2]] >> offset;
    assign aligned = wdata << offset;

    // Generate a byte mask and reject unsupported or misaligned accesses.
    always_comb begin
        fault = 1'b0;
        mask = 4'b0000;
        if (valid) begin
            fault = (addr[31:8] != 0);
            case (funct3)
                3'b000,3'b100: begin // LB, LBU, SB
                    mask = 4'b0001 << addr[1:0];
                    if (store && funct3[2]) fault = 1'b1;
                end
                3'b001,3'b101: begin // LH, LHU, SH
                    mask = 4'b0011 << addr[1:0];
                    if (addr[0] || (store && funct3[2])) fault = 1'b1;
                end
                3'b010: begin // LW, SW
                    mask = 4'b1111;
                    if (addr[1:0] != 0) fault = 1'b1;
                end
                default: fault = 1'b1;
            endcase
        end
    end

    always_comb begin
        rdata = 32'b0;
        if (valid && !store && !fault) begin
            case (funct3)
                3'b000: rdata = {{24{shifted[7]}},shifted[7:0]};
                3'b001: rdata = {{16{shifted[15]}},shifted[15:0]};
                3'b010: rdata = shifted;
                3'b100: rdata = {24'b0,shifted[7:0]};
                3'b101: rdata = {16'b0,shifted[15:0]};
                default: rdata = 32'b0;
            endcase
        end
    end

    integer lane;
    always_ff @(posedge clk) begin
        if (valid && store && !fault)
            for (lane=0;lane<4;lane=lane+1)
                if (mask[lane])
                    ram[addr[7:2]][8*lane +: 8] <= aligned[8*lane +: 8];
    end
endmodule
