`timescale 1ns/1ps

module decoder_2x4_tb;

    reg [1:0] in;
    reg en;

    wire [3:0] y;

    reg [3:0] expected;

    integer i;
    integer errors;

    decoder_2x4 dut (
        .in(in),
        .en(en),
        .y(y)
    );

    initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0, decoder_2x4_tb);

        errors = 0;

        $display("EN IN | OUTPUT");
        $display("--------------");

        for (i = 0; i < 8; i = i + 1) begin

            {en, in} = i[2:0];

            #10;

            expected = en ? (4'b0001 << in)
                          : 4'b0000;

            $display("%b  %b | %b", en, in, y);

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
