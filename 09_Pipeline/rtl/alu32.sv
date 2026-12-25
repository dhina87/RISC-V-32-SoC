`timescale 1ns/1ps
module alu32 (
    input  logic [31:0] a, b,
    input  logic [3:0] op,
    output logic [31:0] result,
    output logic zero, negative, carry, borrow, overflow, invalid
);
    // Internal control codes. The decoder sets op[3] only for SUB and SRA.
    localparam logic [3:0] ADD=4'h0, SLL=4'h1, SLT=4'h2, SLTU=4'h3,
                           XOR_OP=4'h4, SRL=4'h5, OR_OP=4'h6, AND_OP=4'h7,
                           SUB=4'h8, SRA=4'hD;
    logic [32:0] wide;
    logic [31:0] rhs;
    logic sub;
    assign sub = (op == SUB);
    assign rhs = b ^ {32{sub}};
    assign wide = {1'b0,a} + {1'b0,rhs} + {32'b0,sub};

    always_comb begin
        carry = 0;
        borrow = 0;
        overflow = 0;
        invalid = 0;
        case (op)
            ADD, SUB: begin
                result = wide[31:0];
                carry = wide[32]; // During SUB, carry means no unsigned borrow.
                borrow = sub & ~wide[32];
                overflow = ~(a[31] ^ rhs[31]) & (a[31] ^ wide[31]);
            end
            SLL:    result = a << b[4:0];
            SLT:    result = {31'b0, $signed(a) < $signed(b)};
            SLTU:   result = {31'b0, a < b};
            XOR_OP: result = a ^ b;
            SRL:    result = a >> b[4:0];
            OR_OP:  result = a | b;
            AND_OP: result = a & b;
            SRA:    result = $signed(a) >>> b[4:0];
            default: begin
                result = 0;
                invalid = 1;
            end
        endcase
    end
    assign zero = (result == 0);
    assign negative = result[31];
endmodule
