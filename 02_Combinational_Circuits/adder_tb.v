`timescale 1ns/1ps

module adder_tb;

    reg a, b, cin;

    wire half_sum;
    wire half_carry;
    wire full_sum;
    wire full_carry;

    reg [1:0] expected_half;
    reg [1:0] expected_full;

    integer i;
    integer errors;

    adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .half_sum(half_sum),
        .half_carry(half_carry),
        .full_sum(full_sum),
        .full_carry(full_carry)
    );

    initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0, adder_tb);

        errors = 0;

        $display("A B Cin | HS HC | FS FC");
        $display("-----------------------");

        for (i = 0; i < 8; i = i + 1) begin

            {a, b, cin} = i[2:0];

            #10;

            expected_half = a + b;
            expected_full = a + b + cin;

            $display("%b %b  %b  |  %b  %b |  %b  %b",
                     a, b, cin,
                     half_sum, half_carry,
                     full_sum, full_carry);

            if ({half_carry, half_sum} !== expected_half) begin
                $display("ERROR: Half adder mismatch");
                errors = errors + 1;
            end

            if ({full_carry, full_sum} !== expected_full) begin
                $display("ERROR: Full adder mismatch");
                errors = errors + 1;
            end

        end

        if (errors == 0)
            $display("TEST PASSED: All 8 combinations verified");
        else
            $fatal(1, "TEST FAILED: %0d errors", errors);

        $finish;

    end

endmodule
