`timescale 1ns/1ps

module decoder_2x4(
    input [1:0] in,
    input en,
    output reg [3:0] y
);

    always @(*) begin

        if (en) begin

            case (in)

                2'b00: y = 4'b0001;
                2'b01: y = 4'b0010;
                2'b10: y = 4'b0100;
                2'b11: y = 4'b1000;

                default: y = 4'b0000;

            endcase

        end

        else begin

            y = 4'b0000;

        end

    end

endmodule
