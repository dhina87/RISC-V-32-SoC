`timescale 1ns/1ps

module alu4_tb;
    reg [3:0] a, b;
    reg [2:0] op;
    wire [3:0] result;
    wire carry, borrow, overflow, zero, negative;
    integer t;
    reg [4:0] ref_sum;
    reg [3:0] expected;
    reg exp_c;
    integer sa, sb, exact;
    reg exp_b, exp_v;

    alu4 dut (
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .carry(carry),
        .borrow(borrow),
        .overflow(overflow),
        .zero(zero),
        .negative(negative)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, alu4_tb);
        for (t = 0; t < 2048; t = t + 1) begin
            {op, a, b} = t[10:0];
            #10;
            // Independent reference using integer arithmetic.
            sa = $signed({{28{a[3]}}, a});
            sb = $signed({{28{b[3]}}, b});
            ref_sum = {1'b0,a} + {1'b0,b};
            exp_b = (op == 1) && (a < b);
            exp_c = (op == 1) ? (a >= b) : ref_sum[4];
            exact = (op == 1) ? sa - sb : sa + sb;
            exp_v = (exact < -8) || (exact > 7);
            expected = exact[3:0];
            if (op >= 2) begin
                {exp_c, exp_b, exp_v} = 3'b000;
                case (op)
                    2: expected = a & b;
                    3: expected = a | b;
                    4: expected = a ^ b;
                    5: expected = a * (2 ** b[1:0]);
                    6: expected = a / (2 ** b[1:0]);
                    7: expected = (sa < sb) ? 4'd1 : 4'd0;
                endcase
            end
            if ({result, carry, borrow, overflow, zero, negative} !==
                {expected, exp_c, exp_b, exp_v, (expected == 0), expected[3]}) begin
                $display("Packed order: result, carry, borrow, overflow, zero, negative");
                $fatal(1, "a=%b b=%b op=%b expected=%b got=%b",
                       a, b, op, {expected, exp_c, exp_b, exp_v, (expected == 0), expected[3]},
                       {result, carry, borrow, overflow, zero, negative});
            end
        end
        $display("PASS alu4: %0d cases", t);
        $finish;
    end
endmodule
