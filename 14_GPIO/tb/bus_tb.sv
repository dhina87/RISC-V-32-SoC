`timescale 1ns/1ps
module bus_tb;
    reg clk=0,rst=1,valid=0,wr=0;
    reg [7:0] addr;
    reg [31:0] wdata,gpio_in=0;
    reg [3:0] wstrb;
    wire ready,error;
    wire [31:0] gpio_out,gpio_oe,rdata;
    gpio32 dut(.*);
    always #20 clk=~clk;
    integer count=0,i,j;
    reg [31:0] out_ref=0,dir_ref=0,seed=32'h1324abcd;
    task automatic access(input bit write_op,input [7:0] offset,
                          input [31:0] value,input [3:0] lanes);
        integer k;
        reg fault;
        reg [31:0] expected;
        begin
            valid=1; wr=write_op; addr=offset; wdata=value; wstrb=lanes;
            fault=1; expected=0;
            if(!write_op) case(offset)
                0: begin fault=0; expected=gpio_in; end
                4: begin fault=0; expected=out_ref; end
                8: begin fault=0; expected=dir_ref; end
                default: ;
            endcase
            else if(offset>=4 && offset<=20 && offset%4==0) begin
                fault=0;
                for(k=0;k<32;k=k+1) if(lanes[k/8]) begin
                    case(offset)
                        4: out_ref[k]=value[k];
                        8: dir_ref[k]=value[k];
                        12: if(value[k]) out_ref[k]=1;
                        16: if(value[k]) out_ref[k]=0;
                        20: if(value[k]) out_ref[k]=!out_ref[k];
                        default: ;
                    endcase
                end
            end
            #10;
            if({ready,error,rdata}!=={1'b1,fault,expected})
                $fatal(1,"bus transaction %d offset %h read %h expected %h error %b",count,offset,rdata,expected,error);
            @(negedge clk);
            if({gpio_oe,gpio_out}!=={dir_ref,out_ref})
                $fatal(1,"state mismatch transaction %d offset %h",count,offset);
            count=count+1; valid=0;
        end
    endtask
    initial begin
        if($test$plusargs("wave")) begin $dumpfile("bus.vcd"); $dumpvars(1,bus_tb); end
        repeat(2) @(negedge clk);
        if({ready,error,gpio_out,gpio_oe}!==66'b0) $fatal(1,"reset");
        rst=0;
        access(1,4,32'h55aa00ff,15);
        access(1,8,32'h0000ffff,15);
        access(1,12,32'h00000f00,15);
        access(1,16,32'h0000000f,15);
        access(1,20,32'h0000ffff,15);
        access(0,4,0,0);
        access(0,8,0,0);
        // Exhaust every byte offset for read and write.
        for(i=0;i<256;i=i+1) begin
            access(0,i,0,0); access(1,i,32'h12345678,15);
        end
        for(i=0;i<16;i=i+1) for(j=1;j<=5;j=j+1) begin
            access(1,j*4,32'ha55af00f,i);
            access(1,j*4,32'h5aa50ff0,i);
        end
        for(i=0;i<2048;i=i+1) begin
            seed=seed*1664525+1013904223;
            access(seed[9],(seed[31:28]%6)*4,seed,seed[7:4]);
        end
        wr=1; addr=20; wstrb=15; wdata='1; valid=0;
        repeat(3) @(negedge clk);
        if(gpio_out!==out_ref || error!==0) $fatal(1,"idle write");
        rst=1; valid=1; @(negedge clk);
        if({ready,error,gpio_out,gpio_oe}!==66'b0) $fatal(1,"reset priority");
        $display("PASS bus: %0d transfers, all offsets and byte masks",count);
        $finish;
    end
endmodule
