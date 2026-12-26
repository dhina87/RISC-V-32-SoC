`timescale 1ns/1ps
module firmware_tb;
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
    reg [39:0] message="RV32I";
    integer k;
    // Decode the serial wire independently at the bit centers.
    initial forever begin
        @(negedge tx);
        #4340;
        for(k=0;k<10;k=k+1) begin
            if(k!=0) #8680;
            frame[k]=tx;
        end
        if(frames>=5 || frame!=={1'b1,message[39-frames*8 -: 8],1'b0})
            $fatal(1,"UART mismatch %h",frame);
        $write("%c",frame[8:1]); frames=frames+1;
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
        if($test$plusargs("wave")) begin $dumpfile("build/firmware.vcd"); $dumpvars(1,firmware_tb); end
        repeat(4) @(negedge clk); rst=0;
        wait(trap); @(negedge clk);
        if(cause!==3 || dut.u_imem.rom[trap_pc[9:2]]!==32'h00100073) $fatal(1,"unexpected trap cause=%d pc=%h",cause,trap_pc);
        if(gpio_oe!==255 || pins!==32'h123456aa) $fatal(1,"GPIO %h",pins);
        if(dut.fabric.u_ram.ram[16]!==0 || dut.fabric.u_ram.ram[17]!==32'h123456aa ||
           dut.fabric.u_ram.ram[18]!==1) $fatal(1,"bad RAM signature");
        if(events!=1 || timer_irq!==0 || frames!=5 || dut.rf.regs[2]!==256 ||
           dut.rf.regs[10]!==0 || dut.store_count!==stores) $fatal(1,"bad completion state");
        $display("\nPASS C firmware: UART loopback, GPIO, timer, stack and EBREAK");
        $display("cycles=%0d retired=%0d stalls=%0d redirects=%0d",cycles,retired,dut.stall_count,dut.flush_count);
        $finish;
    end
endmodule
