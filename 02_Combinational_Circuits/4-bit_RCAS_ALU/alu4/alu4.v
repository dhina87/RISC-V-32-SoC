`timescale 1ns/1ps

module alu4(
    input wire [3:0] a, b,
    input wire [2:0] op,
    output reg [3:0] result,
    output wire carry, borrow, overflow, zero, negative
);
    wire sub = (op == 3'd1);
    wire arithmetic = (op == 3'd0) | sub;
    wire [3:0] sum;
    // Subtraction uses A + complement(B) + 1.
    wire [3:0] rhs = b ^ {4{sub}};
    wire [4:0] c;
    assign c[0] = sub;

    // Each stage passes its carry to the next higher bit.
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : stage
            wire p = a[i] ^ rhs[i];
            assign sum[i] = p ^ c[i];
            assign c[i+1] = (a[i] & rhs[i]) | (p & c[i]);
        end
    endgenerate

    always @(*) begin
        case (op)
            3'd0, 3'd1: result = sum;
            3'd2: result = a & b;
            3'd3: result = a | b;
            3'd4: result = a ^ b;
            3'd5: result = a << b[1:0];
            3'd6: result = a >> b[1:0];
            3'd7: result = {3'b000, ($signed(a) < $signed(b))};
            default: result = 4'b0000;
        endcase
    end
    assign zero = (result == 0);
    assign negative = result[3];
    assign carry = arithmetic & c[4];
    assign borrow = sub & ~c[4];
    // Signed overflow occurs when the carries into and out of bit 3 differ.
    assign overflow = arithmetic & (c[3] ^ c[4]);
endmodule
