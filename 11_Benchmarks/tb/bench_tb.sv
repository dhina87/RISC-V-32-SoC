`timescale 1ns/1ps
module bench_tb;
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

    integer cycles, retired, stalls, redirects, total=0, runs=0;
    logic prev_store;
    logic [31:0] prev_addr,prev_data;
    logic [2:0] prev_f3;
    reg [127:0] workload;
    initial #200000 $fatal(1,"timeout");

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
            if (cycles>5000) $fatal(1,"progress timeout");
            if (stall && flush) $fatal(1,"conflicting controls");
            if (stall) stalls=stalls+1;
            if (flush) redirects=redirects+1;
            if (!trap) clocks=clocks+1;
            if (retire) begin
                if (runs == 1 && cycles >= 84 && cycles <= 89)
                    $display("cycle=%0d pc=%h x1=%0d a=%0d b=%0d ref=%0d pipe=%0d",
                        cycles+1, rpc,
                        golden.cpu.rf.regs[1],
                        golden.cpu.a,
                        golden.cpu.b,
                        rwb, wb_data);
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
            // Advance reference CPU before pipeline clock edge
            #1;
            refclk = retire;

            #1;
            clk = 1;

            #4;
            clk = 0;
            refclk = 0;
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
            if (cycles_count !== instret_count+4+stall_count+2*flush_count)
                $fatal(1,"unexpected cycle accounting for %0s",workload);
            $fdisplay(fd,"%0s,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0.5f,%0.5f,%0.2f",
                workload,cycles_count,instret_count,stall_count,flush_count,branch_count,
                taken_count,load_count,store_count,forward_count,
                1.0*cycles_count/instret_count,1.0*instret_count/cycles_count,
                100.0*instret_count/cycles_count);
            $display("PASS %0s: cycles=%0d retired=%0d stalls=%0d redirects=%0d CPI=%0.4f",
                     workload,cycles_count,instret_count,stall_count,flush_count,1.0*cycles_count/instret_count);
            runs=runs+1; total=total+retired;
        end
    endtask

    task automatic bench(input [127:0] name);
        integer n;
        string path;
        begin
            workload=name;
            path=$sformatf("programs/%0s.hex",name);
            $readmemh(path,dut.u_imem.rom);
            $readmemh(path,golden.u_imem.rom);
            for(n=0;n<64;n=n+1) begin
                dut.u_dmem.ram[n]=(name=="bubble_sort") ? 16-n : n+1;
                golden.u_dmem.ram[n]=dut.u_dmem.ram[n];
            end
            reset_cpu();
            while (!trap) tick();
            if (rt!==1 || cause!==3 || why!==3 || trap_pc!==rpc)
                $fatal(1,"Expected EBREAK at same PC on both CPUs");
            case (name)
                "independent": for(n=1;n<=8;n=n+1)
                    if(dut.rf.regs[n]!==64) $fatal(1,"independent result");
                "dependent": if(dut.rf.regs[1]!==512) $fatal(1,"dependent result");
                "load_use","scheduled": begin
                    if(dut.rf.regs[3]!==2080 || loads!=64) $fatal(1,"array sum");
                    if(stalls!=((name=="scheduled")?0:64)) $fatal(1,"load interlock");
                end
                "branch": if(dut.rf.regs[1]!==0 || takens!=127) $fatal(1,"loop count");
                "fibonacci": if(dut.rf.regs[1]!==102334155) $fatal(1,"F(40)");
                "bubble_sort": for(n=0;n<16;n=n+1)
                    if(dut.u_dmem.ram[n]!==n+1) $fatal(1,"sort index %0d",n);
                default: $fatal(1,"unknown program");
            endcase
            audit();
        end
    endtask
    initial begin
        fd=$fopen("benchmarks.csv","w");
        if (!fd) $fatal(1,"Close benchmarks.csv and retry");
        $fdisplay(fd,"workload,cycles,retired,stalls,redirects,branches,taken,loads,stores,forwarded_operands,cpi,ipc,efficiency_percent");
        if ($test$plusargs("wave")) begin
            $dumpfile("bench.vcd"); $dumpvars(1,bench_tb);
        end
        #1;
        bench("independent"); bench("dependent");
        bench("load_use"); bench("scheduled");
        bench("branch"); bench("fibonacci"); bench("bubble_sort");
        $fclose(fd);
        $display("PASS %0d benchmarks, %0d instructions",runs,total);
        $finish;
    end
endmodule
