`timescale 1ns/1ps
module rx_tb;
    reg clk=0,rst=1,rx=1;
    wire [7:0] data;
    wire valid,frame_error,busy;
    uart_rx dut(.*);
    always #20 clk=~clk;
    integer count=0,errors=0,j;
    reg [7:0] expected;
    reg bad;
    initial #30000000 $fatal(1,"timeout");
    always @(negedge clk) if (!rst) begin
        if(valid) begin
            if(bad || data!==expected) $fatal(1,"wrong byte %h expected %h",data,expected);
            count=count+1;
        end
        if(frame_error) begin
            if(!bad) $fatal(1,"unexpected error");
            errors=errors+1;
        end
    end
    // Independent serial source, period in ns, no extra idle between frames.
    task automatic send(input [7:0] value,input integer period,input bit corrupt);
        integer i,old_count,old_errors;
        begin
            expected=value; bad=corrupt; old_count=count; old_errors=errors;
            rx=0; #(period);
            for(i=0;i<8;i=i+1) begin rx=value[i]; #(period); end
            rx=!corrupt; #(period);
            if(count!=old_count+(!corrupt) || errors!=old_errors+corrupt)
                $fatal(1,"pulse count for %h",value);
        end
    endtask
    initial begin
        if($test$plusargs("wave")) begin
            $dumpfile("rx.vcd"); $dumpvars(1,rx_tb);
        end
        bad=0; #173; rst=0; #200;
        rx=0; #1600; rx=1; #10000;
        if(count || errors || busy) $fatal(1,"false start");
        send(8'h55,8681,1);
        #100000;
        if(errors!=1 || count!=0) $fatal(1,"break");
        rx=1; #9000;
        send(8'ha5,8507,0); send(8'h5a,8854,0);
        if($test$plusargs("wave")) $dumpoff;
        for(j=0;j<256;j=j+1) send(j[7:0],8681,0);
        if(count!=258 || errors!=1) $fatal(1,"totals");
        $display("PASS RX: 258 good frames, false start, bad stop, break and recovery");
        $finish;
    end
endmodule
