`timescale 1ns/1ps

module addsub4(
    input wire [3:0] a, b,
    input wire sub,
    output wire [3:0] result,
    output wire carry, borrow, overflow
);
    // Subtraction uses A + complement(B) + 1.
    wire [3:0] rhs = b ^ {4{sub}};
    wire [4:0] c;
    assign c[0] = sub;

    // Each stage passes its carry to the next higher bit.
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : stage
            wire p = a[i] ^ rhs[i];
            assign result[i] = p ^ c[i];
            assign c[i+1] = (a[i] & rhs[i]) | (p & c[i]);
        end
    endgenerate
    assign carry = c[4];
    assign borrow = sub & ~c[4];
    // Signed overflow occurs when the carries into and out of bit 3 differ.
    assign overflow = (c[3] ^ c[4]);
endmodule
