`timescale 1ns/1ps
module bus_tb;
    reg clk=0,rst=1,valid=0,wr=0;
    reg [7:0] addr=0;
    reg [31:0] wdata=0;
    reg [3:0] wstrb=0;
    wire ready,error,irq,expired;
    wire [31:0] rdata;
    timer32 dut(.*);
    always #20 clk=~clk;
    initial #1000000 $fatal(1,"timeout");
    integer transfers=0,i,j,k;
    reg [31:0] refval;
    task automatic bus(input bit op,input [7:0] a,input [31:0] d,
                       input [3:0] lanes,input bit fault);
        begin
            valid=1; wr=op; addr=a; wdata=d; wstrb=lanes;
            #10;
            if({ready,error}!=={1'b1,fault} || rdata!==(op ? 32'b0 : d))
                $fatal(1,"transfer %d addr=%h data=%h expected=%h err=%b",transfers,a,rdata,d,error);
            @(negedge clk); valid=0; transfers=transfers+1;
        end
    endtask
    task automatic put(input [7:0] a,input [31:0] d);
        bus(1,a,d,15,0);
    endtask
    task automatic get(input [7:0] a,input [31:0] d);
        bus(0,a,d,0,0);
    endtask
    initial begin
        if($test$plusargs("wave")) begin $dumpfile("bus.vcd"); $dumpvars(0,bus_tb); end
        repeat(3) @(negedge clk);
        if({ready,irq,expired,error}!==0) $fatal(1,"reset");
        rst=0;
        get(0,0); get(4,0); get(8,1); get(12,0); get(16,0);
        put(8,0);
        for(i=0;i<256;i=i+1) begin
            bus(0,i,0,0,i>16 || i%4!=0);
            bus(1,i,0,15,i>16 || i%4!=0 || i==12);
        end
        for(j=4;j<=8;j=j+4) for(i=0;i<16;i=i+1) begin
            put(j,32'ha5a5a5a5);
            bus(1,j,32'h5a5a5a5a,i,0);
            refval=32'ha5a5a5a5;
            for(k=0;k<4;k=k+1) if(i[k]) refval[8*k+:8]=8'h5a;
            get(j,refval);
        end
        put(4,0); put(8,2); put(0,1);
        get(12,0); get(12,1);
        if({expired,irq}!==2'b10) $fatal(1,"masked event");
        get(16,1); get(0,0); put(0,4);
        if(!irq) $fatal(1,"unmask");
        bus(1,16,1,14,0); put(16,0); get(16,1);
        put(16,1); get(16,0);
        if(irq!==0) $fatal(1,"ack");
        put(0,7); get(12,0); put(16,1);
        if({expired,irq}!==2'b11) $fatal(1,"expiry vs clear");
        put(16,1);
        if({expired,irq}!==0) $fatal(1,"clear between events");
        put(8,5); get(12,0); get(12,1);
        bus(1,0,0,14,0); get(12,3);
        put(4,2); get(12,0);
        rst=1; valid=1; wr=1; addr=0; wdata=7; wstrb=15;
        @(negedge clk);
        if({ready,irq,expired,error}!==0) $fatal(1,"reset priority");
        rst=0; get(0,0); get(4,0); get(8,1); get(12,0); get(16,0);
        $display("PASS bus: %0d transfers including masks, faults and IRQ priority",transfers);
        $finish;
    end
endmodule
