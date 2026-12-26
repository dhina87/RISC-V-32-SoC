`timescale 1ns/1ps
module pads_tb;
    reg clk=0,rst=1,valid=0,wr=0;
    reg [7:0] addr=0;
    reg [31:0] wdata=0,ext_en=0,ext_data=0;
    reg [3:0] wstrb=15;
    wire ready,error;
    wire [31:0] gpio_out,gpio_oe,rdata,gpio_in;
    tri [31:0] pins;
    gpio32 dut(.*);
    gpio_pads pads(.*);
    genvar k;
    generate for(k=0;k<32;k=k+1) begin : external_source
        assign pins[k]=ext_en[k] ? ext_data[k] : 1'bz;
    end endgenerate
    always #20 clk=~clk;
    integer i;
    reg [31:0] one;
    task automatic put(input [7:0] a,input [31:0] d);
        begin
            valid=1; wr=1; addr=a; wdata=d;
            @(negedge clk);
            if(error!==0 || ready!==1) $fatal(1,"write");
            valid=0; wr=0; addr=0;
        end
    endtask
    initial begin
        if($test$plusargs("wave")) begin $dumpfile("pads.vcd"); $dumpvars(1,pads_tb); end
        repeat(3) @(negedge clk);
        if(pins!==32'hzzzzzzzz) $fatal(1,"pins driven on reset");
        rst=0; valid=1; ext_en='1; ext_data=0;
        repeat(2) @(negedge clk);
        for(i=0;i<32;i=i+1) begin
            one=32'b1<<i;
            ext_data=one;
            @(negedge clk);
            if(rdata!==0) $fatal(1,"early sample %d",i);
            @(negedge clk);
            if(rdata!==one) $fatal(1,"input pin %d",i);
            ext_data=0; repeat(2) @(negedge clk);
            ext_en=~one;
            put(4,one); put(8,one);
            if(pins!==one) $fatal(1,"drive high %d",i);
            put(20,one);
            if(pins!==0) $fatal(1,"drive low %d",i);
            put(8,0);
            if(pins[i]!==1'bz) $fatal(1,"release %d",i);
            ext_en='1; valid=1; repeat(2) @(negedge clk);
        end
        ext_data=32'h12345678; ext_en=32'hffff0000;
        put(4,32'habcd9876); put(8,32'h0000ffff);
        valid=1; repeat(2) @(negedge clk);
        if(pins!==32'h12349876 || rdata!==32'h12349876) $fatal(1,"mixed read");
        ext_en=0; rst=1; @(negedge clk);
        if(pins!==32'hzzzzzzzz) $fatal(1,"reset release");
        $display("PASS pads: 32 pins, synchronization, high-Z and mixed directions");
        $finish;
    end
endmodule
