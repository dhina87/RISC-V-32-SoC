`timescale 1ns/1ps

module addsub4_tb;
    reg [3:0] a, b;
    reg sub;
    wire [3:0] result;
    wire carry, borrow, overflow;
    integer t;
    reg [4:0] ref_sum;
    reg [3:0] expected;
    reg exp_c;
    integer sa, sb, exact;
    reg exp_b, exp_v;

    addsub4 dut (
        .a(a),
        .b(b),
        .sub(sub),
        .result(result),
        .carry(carry),
        .borrow(borrow),
        .overflow(overflow)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, addsub4_tb);
        for (t = 0; t < 512; t = t + 1) begin
            {sub, a, b} = t[8:0];
            #10;
            // Independent reference using integer arithmetic.
            sa = $signed({{28{a[3]}}, a});
            sb = $signed({{28{b[3]}}, b});
            ref_sum = {1'b0,a} + {1'b0,b};
            exp_b = sub && (a < b);
            exp_c = sub ? (a >= b) : ref_sum[4];
            exact = sub ? sa - sb : sa + sb;
            exp_v = (exact < -8) || (exact > 7);
            expected = exact[3:0];
            if ({result, carry, borrow, overflow} !==
                {expected, exp_c, exp_b, exp_v}) begin
                $display("Packed order: result, carry, borrow, overflow");
                $fatal(1, "a=%b b=%b sub=%b expected=%b got=%b",
                       a, b, sub, {expected, exp_c, exp_b, exp_v},
                       {result, carry, borrow, overflow});
            end
        end
        $display("PASS addsub4: %0d cases", t);
        $finish;
    end
endmodule
