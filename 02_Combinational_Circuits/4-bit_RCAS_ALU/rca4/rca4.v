`timescale 1ns/1ps

module rca4(
    input wire [3:0] a, b,
    input wire cin,
    output wire [3:0] result,
    output wire carry
);
    wire [4:0] c;
    assign c[0] = cin;

    // Each stage passes its carry to the next higher bit.
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : stage
            wire p = a[i] ^ b[i];
            assign result[i] = p ^ c[i];
            assign c[i+1] = (a[i] & b[i]) | (p & c[i]);
        end
    endgenerate
    assign carry = c[4];
endmodule
