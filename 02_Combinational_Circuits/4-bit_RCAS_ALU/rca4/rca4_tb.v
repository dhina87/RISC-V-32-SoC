`timescale 1ns/1ps

module rca4_tb;
    reg [3:0] a, b;
    reg cin;
    wire [3:0] result;
    wire carry;
    integer t;
    reg [4:0] ref_sum;
    reg [3:0] expected;
    reg exp_c;

    rca4 dut (
        .a(a),
        .b(b),
        .cin(cin),
        .result(result),
        .carry(carry)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, rca4_tb);
        for (t = 0; t < 512; t = t + 1) begin
            {cin, a, b} = t[8:0];
            #10;
            ref_sum = {1'b0,a} + {1'b0,b} + cin;
            {exp_c, expected} = ref_sum;
            if ({result, carry} !==
                {expected, exp_c}) begin
                $display("Packed order: result, carry");
                $fatal(1, "a=%b b=%b cin=%b expected=%b got=%b",
                       a, b, cin, {expected, exp_c},
                       {result, carry});
            end
        end
        $display("PASS rca4: %0d cases", t);
        $finish;
    end
endmodule
