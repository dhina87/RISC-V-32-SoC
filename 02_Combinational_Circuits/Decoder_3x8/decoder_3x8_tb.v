`timescale 1ns/1ps

module decoder_3x8_tb;

    reg [2:0] in;
    reg en;

    wire [7:0] y;

    reg [7:0] expected;

    integer i;
    integer errors;

    decoder_3x8 dut (
        .in(in),
        .en(en),
        .y(y)
    );

    initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0, decoder_3x8_tb);

        errors = 0;

        $display("EN IN  | OUTPUT");
        $display("-----------------");

        for (i = 0; i < 16; i = i + 1) begin

            {en, in} = i[3:0];

            #10;

            expected = 8'b00000000;

            if (en)
                expected[in] = 1'b1;

            $display("%b  %b | %b", en, in, y);

            if (y !== expected) begin

                $display("ERROR: Expected %b, Got %b",
                         expected, y);

                errors = errors + 1;

            end

        end

        if (errors == 0)
            $display("TEST PASSED: All 16 combinations verified");
        else
            $fatal(1, "TEST FAILED: %0d errors", errors);

        $finish;

    end

endmodule
