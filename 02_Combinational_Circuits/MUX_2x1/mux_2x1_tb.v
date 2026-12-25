`timescale 1ns/1ps

module mux_2x1_tb;

    reg a, b, sel;
    wire y;

    reg expected;

    integer i;
    integer errors;

    mux_2x1 dut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0, mux_2x1_tb);

        errors = 0;

        $display("A B SEL | Y");
        $display("-----------");

        for (i = 0; i < 8; i = i + 1) begin

            {a, b, sel} = i[2:0];

            #10;

            expected = (~sel & a) | (sel & b);

            $display("%b %b  %b  | %b",
                     a, b, sel, y);

            if (y !== expected) begin
                $display("ERROR: Expected %b, Got %b",
                         expected, y);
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
