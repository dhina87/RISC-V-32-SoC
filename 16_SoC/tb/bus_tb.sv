`timescale 1ns/1ps
module bus_tb;
    reg clk=0,rst=1,valid=0,store=0,rx=1;
    reg [2:0] funct3=2;
    reg [31:0] addr,wdata,gpio_in=0;
    wire [31:0] rdata,gpio_out,gpio_oe;
    wire tx,timer_irq,fault;
    soc_bus dut(.*);
    always #20 clk=~clk;
    task automatic access(input bit wr,input [31:0] a,d,input bit bad);
        begin
            valid=1; store=wr; addr=a; wdata=d; #10;
            if(fault!==bad || (!wr && rdata!==d)) $fatal(1,"addr=%h error=%b read=%h expected=%h",a,fault,rdata,d);
            @(negedge clk); valid=0;
        end
    endtask
    task automatic send(input [7:0] b,input bit stop);
        integer i;
        begin
            rx=0; #8680;
            for(i=0;i<8;i=i+1) begin rx=b[i]; #8680; end
            rx=stop; #8680; rx=1; #8680;
        end
    endtask
    initial begin
        repeat(3) @(negedge clk); rst=0;
        access(1,0,32'habcd1234,0);
        access(1,32'h204,55,0);
        access(1,32'h304,99,0);
        access(1,32'hffff0204,0,1);
        access(1,32'h30c,1,1);
        access(1,32'h206,0,1);
        access(0,32'h108,0,1);
        access(0,32'h204,55,0);
        access(0,32'h304,99,0);
        access(0,0,32'habcd1234,0);
        access(1,256,65,0); access(1,256,66,1);
        send(42,1); send(43,1); send(44,0);
        access(0,260,15,0); access(1,260,12,0);
        access(0,260,3,0); access(0,256,42,0);
        access(0,260,1,0); access(0,256,0,0);
        $display("PASS bus: address isolation, invalid accesses, busy TX, RX overrun and framing");
        $finish;
    end
endmodule
