`timescale 1ns/1ps
module timing_tb;
    reg clk=0,rst=1,valid=0,wr=0;
    reg [7:0] addr=0;
    reg [31:0] wdata=0;
    reg [3:0] wstrb=15;
    wire ready,error,irq,expired;
    wire [31:0] rdata;
    timer32 dut(.*);
    always #20 clk=~clk;
    initial #10000000 $fatal(1,"timeout");
    task automatic put(input [7:0] a,input [31:0] d);
        begin
            valid=1; wr=1; addr=a; wdata=d;
            @(negedge clk);
            if({ready,error}!==2'b10) $fatal(1,"write failed");
            valid=0; wr=0;
        end
    endtask
    integer runs=0,p,c;
    task automatic test_interval(input integer div,input integer ticks,input bit repeat_mode);
        integer n,period,expected_count;
        reg hit,active;
        begin
            put(0,0); put(16,1); put(4,div-1); put(8,ticks);
            put(0,repeat_mode ? 7 : 5);
            period=div*ticks;
            valid=1; addr=12;
            if({irq,expired}!==0) $fatal(1,"early expiry");
            for(n=1;n<=period*3+1;n=n+1) begin
                @(negedge clk);
                hit=repeat_mode ? (n%period==0) : (n==period);
                active=repeat_mode || n<period;
                expected_count=active ? (n%period)/div : 0;
                if(expired!==hit || irq!==(n>=period) || rdata!==expected_count || dut.enable!==active)
                    $fatal(1,"div=%d ticks=%d cycle=%d count=%d hit=%b irq=%b",div,ticks,n,rdata,expired,irq);
            end
            valid=0; runs=runs+1;
        end
    endtask
    initial begin
        if($test$plusargs("wave")) begin $dumpfile("timing.vcd"); $dumpvars(0,timing_tb); end
        repeat(3) @(negedge clk); rst=0;
        test_interval(3,4,0); test_interval(3,4,1);
        if($test$plusargs("wave")) $dumpoff;
        for(p=1;p<=8;p=p+1) for(c=1;c<=10;c=c+1) begin
            test_interval(p,c,0); test_interval(p,c,1);
        end
        test_interval(25,1000,1); // 1 ms at 25 MHz
        $display("PASS timing: %0d cases including 1 ms periodic",runs);
        $finish;
    end
endmodule
