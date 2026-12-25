`timescale 1ns/1ps

module logic_gates_tb;

    reg a, b;

    wire and_out, or_out, not_out;
    wire nand_out, nor_out;
    wire xor_out, xnor_out;

    integer i;
    integer errors;

    logic_gates dut (
        .a(a),
        .b(b),
        .and_out(and_out),
        .or_out(or_out),
        .not_out(not_out),
        .nand_out(nand_out),
        .nor_out(nor_out),
        .xor_out(xor_out),
        .xnor_out(xnor_out)
    );

    initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0, logic_gates_tb);

        errors = 0;

        $display("A B | AND OR NOT NAND NOR XOR XNOR");
        $display("----------------------------------");

        for (i = 0; i < 4; i = i + 1) begin

            {a, b} = i[1:0];

            #10;

            $display("%b %b |  %b   %b   %b    %b    %b   %b    %b",
                     a, b, and_out, or_out, not_out,
                     nand_out, nor_out, xor_out, xnor_out);

            case ({a, b})

                2'b00:
                    if ({and_out, or_out, not_out,
                         nand_out, nor_out, xor_out,
                         xnor_out} !== 7'b0011101)
                        errors = errors + 1;

                2'b01:
                    if ({and_out, or_out, not_out,
                         nand_out, nor_out, xor_out,
                         xnor_out} !== 7'b0111010)
                        errors = errors + 1;

                2'b10:
                    if ({and_out, or_out, not_out,
                         nand_out, nor_out, xor_out,
                         xnor_out} !== 7'b0101010)
                        errors = errors + 1;

                2'b11:
                    if ({and_out, or_out, not_out,
                         nand_out, nor_out, xor_out,
                         xnor_out} !== 7'b1100001)
                        errors = errors + 1;

            endcase

        end

        if (errors == 0)
            $display("TEST PASSED: All logic gates verified");
        else
            $fatal(1, "TEST FAILED: %0d errors", errors);

        $finish;

    end

endmodule