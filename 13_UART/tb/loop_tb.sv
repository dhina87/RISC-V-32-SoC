`timescale 1ns/1ps
module loop_tb;
    reg clk=0,rst=1,tx_valid=0;
    reg [7:0] tx_data;
    wire tx,tx_ready,tx_busy,tx_done,rx_valid,rx_busy,frame_error;
    wire [7:0] rx_data;
    wire rx=tx;
    uart dut(.*);
    always #20 clk=~clk;
    integer n,k,received=0;
    reg [9:0] expected;
    initial #30000000 $fatal(1,"timeout");
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("loop.vcd"); $dumpvars(1,loop_tb);
        end
        repeat(4) @(negedge clk);
        rst=0;
        @(negedge clk);
        if ({tx,tx_ready,tx_busy,tx_done}!==4'b1100) $fatal(1,"idle");
        for(n=0;n<256;n=n+1) begin
            if (n==3 && $test$plusargs("wave")) $dumpoff;
            tx_data=n[7:0]; tx_valid=1;
            expected={1'b1,tx_data,1'b0};
            for(k=0;k<2170;k=k+1) begin
                @(negedge clk);
                if(tx!==expected[k/217] || {tx_ready,tx_busy,tx_done}!==3'b010)
                    $fatal(1,"TX byte %d clock %d",n,k);
                tx_valid=0; tx_data=~n[7:0];
                if (frame_error!==0) $fatal(1,"unexpected framing error");
                if(rx_valid) begin
                    if(rx_data!==n[7:0] || received!=n) $fatal(1,"RX byte %d",n);
                    received=received+1;
                end
            end
            @(negedge clk);
            if({tx,tx_ready,tx_busy,tx_done,rx_valid}!==5'b11010 || received!=n+1)
                $fatal(1,"completion %d",n);
        end
        tx_valid=1; repeat(400) @(negedge clk);
        rst=1; tx_valid=0; @(negedge clk);
        if({tx,tx_busy,rx_busy,tx_done,rx_valid,frame_error}!==6'b100000)
            $fatal(1,"mid-frame reset");
        $display("PASS TX timing + loopback: 256 bytes and mid-frame reset");
        $finish;
    end
endmodule
