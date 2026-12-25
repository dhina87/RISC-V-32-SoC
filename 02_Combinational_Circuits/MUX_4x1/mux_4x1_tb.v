`timescale 1ns/1ps

module mux_4x1_tb;

    reg a, b, c, d;
    reg [1:0] sel;

    wire y;

    reg [3:0] inputs;
    reg expected;

    integer i;
    integer j;
    integer errors;
    integer tests;

    mux_4x1 dut (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .sel(sel),
        .y(y)
    );

    initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0, mux_4x1_tb);

        errors = 0;
        tests = 0;

        $display("A B C D SEL | Y");
        $display("---------------");

        for (i = 0; i < 16; i = i + 1) begin

            {d, c, b, a} = i[3:0];

            for (j = 0; j < 4; j = j + 1) begin

                sel = j[1:0];

                #10;

                inputs = {d, c, b, a};
                expected = inputs[sel];

                tests = tests + 1;

                $display("%b %b %b %b  %b | %b",
                         a, b, c, d, sel, y);

                if (y !== expected) begin

                    $display("ERROR: Expected %b, Got %b",
                             expected, y);

                    errors = errors + 1;

                end

            end

        end

        if (errors == 0)
            $display("TEST PASSED: All %0d combinations verified",
                     tests);
        else
            $fatal(1, "TEST FAILED: %0d errors", errors);

        $finish;

    end

endmodule
