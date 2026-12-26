`timescale 1ns/1ps
module soc_tb;
    reg clk=0,rst=1;
    always #20 clk=~clk;
    wire tx,timer_irq,trap,commit;
    wire [31:0] gpio_out,gpio_oe,gpio_in,trap_pc,addr,data;
    wire [3:0] cause;
    wire [63:0] cycles,retired;
    tri [31:0] pins;
    assign pins[31:8]=24'h123456;
    gpio_pads pads(.*);
    rv32i_soc dut(.clk(clk),.rst(rst),.tx(tx),.rx(tx),.gpio_in(gpio_in),
        .gpio_oe(gpio_oe),.gpio_out(gpio_out),.timer_irq(timer_irq),
        .trap(trap),.cause(cause),.trap_pc(trap_pc),.store_commit(commit),
        .store_addr(addr),.store_data(data),.cycles_count(cycles),.instret_count(retired));
    integer frames=0,t=0,start_tick=-1,events=0,stores=0;
    reg [9:0] frame;
    integer k;
    // Decode the serial wire independently at the bit centers.
    initial forever begin
        @(negedge tx);
        #4340;
        for(k=0;k<10;k=k+1) begin
            if(k!=0) #8680;
            frame[k]=tx;
        end
        if(frames>1 || frame!=={1'b1,(frames==0 ? 8'h4f : 8'h4b),1'b0})
            $fatal(1,"UART mismatch %h",frame);
        frames=frames+1;
    end
    always @(posedge clk) begin
        t=t+1;
        if(commit) begin
            stores=stores+1;
            if(addr==32'h300 && data==5) start_tick=t;
        end
    end
    always @(posedge timer_irq) begin
        if(t-start_tick!=25000) $fatal(1,"timer interval %d",t-start_tick);
        events=events+1;
    end
    initial #1500000 $fatal(1,"timeout");
    initial begin
        if($test$plusargs("wave")) begin $dumpfile("soc.vcd"); $dumpvars(1,soc_tb); end
        repeat(4) @(negedge clk); rst=0;
        wait(trap); @(negedge clk);
        if(cause!==3 || trap_pc!==152) $fatal(1,"unexpected trap cause=%d pc=%h",cause,trap_pc);
        if(gpio_oe!==255 || pins!==32'h123456aa) $fatal(1,"GPIO %h",pins);
        if(dut.fabric.u_ram.ram[0]!==85 || dut.fabric.u_ram.ram[1]!==32'h123456aa ||
           dut.fabric.u_ram.ram[2]!==79 || dut.fabric.u_ram.ram[3]!==75 ||
           dut.fabric.u_ram.ram[4]!==1) $fatal(1,"RAM signatures %h %h %h %h %h",
           dut.fabric.u_ram.ram[0],dut.fabric.u_ram.ram[1],dut.fabric.u_ram.ram[2],
           dut.fabric.u_ram.ram[3],dut.fabric.u_ram.ram[4]);
        if(events!=1 || timer_irq!==0 || frames!=2 || stores!=14 ||
           dut.store_count!==14 || retired<38 || cycles<=retired) $fatal(1,"events=%d stores=%d",events,stores);
        $display("PASS SoC: UART OK, GPIO 123456AA, timer 25000 clocks, RAM signatures, EBREAK");
        $display("cycles=%0d retired=%0d stalls=%0d redirects=%0d",cycles,retired,dut.stall_count,dut.flush_count);
        $finish;
    end
endmodule
