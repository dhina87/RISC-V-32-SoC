`timescale 1ns/1ps
// Instantiate at the FPGA boundary only. One independent tristate per pin.
module gpio_pads(
    inout wire [31:0] pins,
    input wire [31:0] gpio_out, gpio_oe,
    output wire [31:0] gpio_in
);
    genvar i;
    generate for(i=0;i<32;i=i+1) begin : pad
        assign pins[i]=gpio_oe[i] ? gpio_out[i] : 1'bz;
    end endgenerate
    assign gpio_in=pins;
endmodule
