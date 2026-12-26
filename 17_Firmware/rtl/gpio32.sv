`timescale 1ns/1ps
// One transfer per rising edge while valid && ready. Byte address is local.
module gpio32 (
    input wire clk, rst, valid, wr,
    input wire [7:0] addr,
    input wire [31:0] wdata,
    input wire [3:0] wstrb,
    output wire ready, error,
    output reg [31:0] rdata,
    input wire [31:0] gpio_in,
    output reg [31:0] gpio_out, gpio_oe
);
    localparam [7:0] PIN=8'h00, OUT=8'h04, DIR=8'h08,
                     SET_BITS=8'h0c, CLR_BITS=8'h10, TOGGLE=8'h14;
    (* async_reg = "true" *) reg [31:0] meta, sampled;
    wire [31:0] mask={{8{wstrb[3]}},{8{wstrb[2]}},{8{wstrb[1]}},{8{wstrb[0]}}};
    wire [31:0] bits=wdata & mask;
    wire common=(addr==OUT || addr==DIR);
    wire writable=common || addr==SET_BITS || addr==CLR_BITS || addr==TOGGLE;
    wire readable=common || addr==PIN;
    assign ready=!rst;
    assign error=valid && ready && (wr ? !writable : !readable);

    always @* begin
        rdata=0;
        if (valid && ready && !wr) begin
            case (addr)
                PIN: rdata=sampled;
                OUT: rdata=gpio_out;
                DIR: rdata=gpio_oe;
                default: rdata=0;
            endcase
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            meta<=0; sampled<=0; gpio_out<=0; gpio_oe<=0;
        end else begin
            meta<=gpio_in;
            sampled<=meta;
            if (valid && wr && !error) begin
                case (addr)
                    OUT: gpio_out<=(gpio_out & ~mask) | bits;
                    DIR: gpio_oe<=(gpio_oe & ~mask) | bits;
                    SET_BITS: gpio_out<=gpio_out | bits;
                    CLR_BITS: gpio_out<=gpio_out & ~bits;
                    TOGGLE: gpio_out<=gpio_out ^ bits;
                    default: ;
                endcase
            end
        end
    end
endmodule
