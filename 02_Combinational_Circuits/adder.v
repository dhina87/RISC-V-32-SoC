`timescale 1ns/1ps

module adder(
    input a,
    input b,
    input cin,

    output half_sum,
    output half_carry,

    output full_sum,
    output full_carry
);

    // Half adder
    assign half_sum   = a ^ b;
    assign half_carry = a & b;

    // Full adder
    assign full_sum   = half_sum ^ cin;
    assign full_carry = half_carry | (half_sum & cin);

endmodule
