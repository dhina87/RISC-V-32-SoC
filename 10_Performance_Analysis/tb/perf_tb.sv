`timescale 1ns/1ps
module perf_tb;
    logic clk=0, rst=1, refclk=0;
    wire [31:0] pc_if,pc_id,pc_ex,pc_mem,pc_wb,wb_data,store_addr,store_data,trap_pc;
    wire [4:0] wb_rd;
    wire [3:0] cause;
    wire [1:0] forward_a,forward_b;
    wire valid_id,valid_ex,valid_mem,retire,wb_we,stall,flush,trap,store_commit;
    wire [63:0] cycles_count,instret_count,stall_count,flush_count,branch_count,taken_count,load_count,store_count,forward_count;
    integer fd;
    logic [63:0] clocks,loads,stores,branches,takens;
    rv32i_pipe dut(.*);
    // The single-cycle CPU advances exactly once per retired instruction.
    wire [31:0] rpc,rins,raddr,rstore,rload,rwb;
    wire [4:0] rrd;
    wire [2:0] rf3;
    wire rv,rs,rc,rwe,rt;
    wire [3:0] why;
    rv32i_top golden(.clk(refclk),.rst(rst),.pc(rpc),.instr(rins),
        .addr(raddr),.store_data(rstore),.load_data(rload),.wb_data(rwb),
        .rd(rrd),.funct3(rf3),.mem_valid(rv),.mem_store(rs),
        .store_commit(rc),.wb_we(rwe),.trap(rt),.cause(why));

    integer cycles, retired, stalls, redirects, total=0, runs=0, i,j;
    logic prev_store;
    logic [31:0] prev_addr,prev_data;
    logic [2:0] prev_f3;
    logic [31:0] seed;
    initial #200000 $fatal(1,"timeout");

    task automatic put(input integer slot,input logic [31:0] word);
        begin
            dut.u_imem.rom[slot]=word;
            golden.u_imem.rom[slot]=word;
        end
    endtask
    task automatic clear_rom;
        integer n;
        begin
            for(n=0;n<64;n=n+1) put(n,32'h00100073); // EBREAK sentinel
        end
    endtask
    task automatic reset_cpu;
        begin
            rst=1; #5; clk=1; refclk=1; #5; clk=0; refclk=0; rst=0;
            clocks=0; loads=0; stores=0; branches=0; takens=0;
            prev_store=0; cycles=0; retired=0; stalls=0; redirects=0;
        end
    endtask
    task automatic tick;
        begin
            #4;
            if (cycles>300) $fatal(1,"progress timeout");
            if (stall && flush) $fatal(1,"conflicting controls");
            if (stall) stalls=stalls+1;
            if (flush) redirects=redirects+1;
            if (!trap) clocks=clocks+1;
            if (retire) begin
                case (rins[6:0])
                    7'h03: loads=loads+1;
                    7'h23: stores=stores+1;
                    7'h63: begin
                        branches=branches+1;
                        if (golden.cpu.taken) takens=takens+1;
                    end
                    default: ;
                endcase
                if (rt!==0 || pc_wb!==rpc || wb_we!==rwe ||
                    (rwe && {wb_rd,wb_data}!=={rrd,rwb}) ||
                    prev_store!==rc ||
                    (rc && {prev_addr,prev_data,prev_f3}!=={raddr,rstore,rf3}))
                    $fatal(1,"cycle %0d PC=%h expected %h instr=%h write x%0d=%h expected x%0d=%h",
                           cycles+1,pc_wb,rpc,rins,wb_rd,wb_data,rrd,rwb);
                retired=retired+1;
            end else if (prev_store) $fatal(1,"store without retirement");
            // Store is physically committed in MEM, one cycle before WB tracing.
            prev_store=store_commit; prev_addr=store_addr;
            prev_data=store_data; prev_f3=dut.m.f3;
            #1; refclk=retire; clk=1; #5; clk=0; refclk=0;
            cycles=cycles+1;
        end
    endtask
    task automatic audit;
        integer n;
        begin
            for(n=1;n<32;n=n+1)
                if (dut.rf.regs[n]!==golden.cpu.rf.regs[n]) $fatal(1,"x%0d mismatch",n);
            for(n=0;n<64;n=n+1)
                if (dut.u_dmem.ram[n]!==golden.u_dmem.ram[n]) $fatal(1,"RAM mismatch word %0d",n);
            if (cycles_count!==clocks || instret_count!=={32'b0,retired} ||
                stall_count!=={32'b0,stalls} || flush_count!=={32'b0,redirects} ||
                branch_count!==branches || taken_count!==takens ||
                load_count!==loads || store_count!==stores)
                $fatal(1,"counter mismatch run %0d",runs);
            if (runs==0 && forward_count!==3) $fatal(1,"demo forwarding");
            $fdisplay(fd,"%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0.4f,%0.4f",
                runs,cycles_count,instret_count,stall_count,flush_count,branch_count,
                taken_count,load_count,store_count,forward_count,
                1.0*cycles_count/instret_count,1.0*instret_count/cycles_count);
            if (runs<5) $display("run=%0d cycles=%0d retired=%0d stalls=%0d redirects=%0d CPI=%0.3f IPC=%0.3f",
                runs,cycles_count,instret_count,stall_count,flush_count,
                1.0*cycles_count/instret_count,1.0*instret_count/cycles_count);
            runs=runs+1; total=total+retired;
        end
    endtask
    task automatic run_stop(input logic [3:0] expected);
        begin
            reset_cpu();
            while (!trap) tick();
            if (rt!==1 || cause!==expected || cause!==why || trap_pc!==rpc)
                $fatal(1,"trap pc=%h cause=%d expected pc=%h cause=%d",trap_pc,cause,rpc,expected);
            tick();
            if (!trap || wb_we || store_commit || retire) $fatal(1,"not halted");
            audit();
        end
    endtask
    task automatic fault_test(input logic [31:0] word,input logic [3:0] expected);
        begin
            clear_rom();
            put(0,32'h03700093); // older x1=55 must commit
            put(1,word);
            put(2,32'h00002023); // younger SW must never commit
            put(3,32'h06300113);
            run_stop(expected);
            if (dut.rf.regs[1]!==55 || dut.rf.regs[2]!==0) $fatal(1,"fault ordering");
        end
    endtask

    initial begin
        fd=$fopen("results.csv","w");
        if (!fd) $fatal(1,"Close results.csv and retry");
        $fdisplay(fd,"run,cycles,retired,stalls,redirects,branches,taken,loads,stores,forwarded_operands,cpi,ipc");
        if (!$test$plusargs("quiet")) begin
            $dumpfile("performance.vcd"); $dumpvars(1,perf_tb);
            $dumpvars(1,dut);
        end
        #1; // Let program.hex initialize before any optional ROM patches.
        // Original six instructions. Stop immediately after the first JAL retires.
        reset_cpu();
        while (retired<6 && !trap) tick();
        if (trap || cycles!=10 || stalls!=0 || redirects!=1 ||
            dut.rf.regs[5]!==10 || dut.rf.regs[6]!==20 || dut.rf.regs[7]!==30 ||
            dut.rf.regs[8]!==30 || dut.u_dmem.ram[0]!==30) $fatal(1,"demo failed");
        audit();
        $display("PASS demo: x5=10 x6=20 x7=30 x8=30 RAM[0]=30, 6 retired in %0d cycles",cycles);
        if ($test$plusargs("demo")) $finish;

        // Load-to-ALU, ALU-to-store, load-to-store, load-to-branch.
        clear_rom();
        put(0,32'h00a00093); // addi x1,x0,10
        put(1,32'h00102023); // sw x1,0(x0)
        put(2,32'h00002103); // lw x2,0(x0)
        put(3,32'h001101b3); // add x3,x2,x1
        put(4,32'h00302223); // sw x3,4(x0)
        put(5,32'h00402203); // lw x4,4(x0)
        put(6,32'h00402423); // sw x4,8(x0)
        put(7,32'h00802283); // lw x5,8(x0)
        put(8,32'h00328663); // beq x5,x3,+12
        put(9,32'h00002023); // wrong-path store
        put(10,32'hffffffff); // wrong-path illegal
        put(11,32'h00100313); // x6=1
        put(12,32'h00130313); // x6=2
        put(13,32'h006303b3); // x7=4, newest x6 wins
        run_stop(3);
        if (stalls!=3 || redirects!=1 || dut.rf.regs[7]!==4 ||
            dut.u_dmem.ram[0]!==10 || dut.u_dmem.ram[2]!==20) $fatal(1,"hazard demo");
        $display("PASS hazards: %0d load-use stalls, %0d redirect, x7=4",stalls,redirects);
        if ($test$plusargs("hazards")) $finish;

        clear_rom();
        put(0,32'h00200093); put(1,32'hfff08093); put(2,32'hfe009ee3); // loop
        put(3,32'h0080016f); put(4,32'hffffffff); // jal x2,+8
        put(5,32'h02100193); put(6,32'h00018267); // jalr x4,0(x3) to 32
        put(7,32'hffffffff); put(8,32'h004102b3); // x5=x2+x4
        put(9,32'h00001317); put(10,32'h123453b7); put(11,32'h0ff0000f);
        run_stop(3);
        if (dut.rf.regs[5]!==44 || dut.rf.regs[6]!==32'h1024 || redirects!=3)
            $fatal(1,"jump/link");
        clear_rom();
        put(0,32'h00002083); put(1,32'h00100113); // immediate 1 is not rs2
        put(2,32'h00002003); put(3,32'h000001b3); // load to x0
        run_stop(3);
        if (stalls!=0) $fatal(1,"false stall");

        clear_rom();
        put(0,32'hfff00093); put(1,32'h00102023); put(2,32'h08000113);
        put(3,32'h002000a3); put(4,32'h00100183); put(5,32'h00104203);
        put(6,32'h00001283); put(7,32'h00005303); put(8,32'h000013b7);
        put(9,32'h23438393); put(10,32'h00701123); put(11,32'h00002403);
        run_stop(3);
        if (dut.rf.regs[8]!==32'h123480ff) $fatal(1,"partial stores");
        $display("PASS branches, links, false-stall checks and all load/store widths");
        fault_test(32'hffffffff,2); fault_test(32'h00000073,11);
        fault_test(32'h00100073,3); fault_test(32'h002000ef,0);
        fault_test(32'h00102083,4); fault_test(32'h10002083,5);
        fault_test(32'h000020a3,6); fault_test(32'h10002023,7);
        fault_test(32'h0fc0006f,1); // PC 4 + 252 = 256
        $display("PASS nine fault scenarios");

        // Repeatable dependency-heavy ALU streams, only x0..x7.
        seed=32'h90210;
        for (j=0;j<16;j=j+1) begin
            clear_rom();
            for (i=0;i<63;i=i+1) begin
                seed=seed*32'd1664525+32'd1013904223;
                if (i<8 || seed[30])
                    put(i,{seed[29:18],2'b0,seed[8:6],3'b000,2'b0,seed[5:3],7'h13});
                else
                    put(i,{7'd0,2'b0,seed[11:9],2'b0,seed[8:6],seed[2:0],2'b0,seed[5:3],7'h33});
            end
            run_stop(3);
            if (retired!=63 || stalls!=0) $fatal(1,"stream failed");
        end
        $fclose(fd);
        $display("PASS %0d programs, %0d retirements compared against single-cycle CPU",runs,total);
        $finish;
    end
endmodule
