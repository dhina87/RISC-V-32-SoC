`timescale 1ns/1ps
module rv32i_tb;
    logic clk=0, rst=1;
    wire [31:0] pc, instr, addr, store_data, load_data, wb_data;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire mem_valid, mem_store, store_commit, wb_we, trap;
    wire [3:0] cause;
    integer cycles=0;
    rv32i_top dut(.*);
    always #5 clk=~clk;
    initial #10000 $fatal(1,"Timeout");

    // Sample pending writes before the edge. Check committed state after it.
    task automatic tick(input logic [31:0] p, next_pc,
                        input logic [4:0] dest, input logic [31:0] value,
                        input logic wr_mem);
        begin
            #2;
            if (pc!==p || trap!==0 || wb_we!==(dest!=0) ||
                store_commit!==wr_mem)
                $fatal(1,"pc=%h expected=%h instr=%h trap=%b cause=%d we=%b store=%b",
                       pc,p,instr,trap,cause,wb_we,store_commit);
            if (dest!=0 && {rd,wb_data}!=={dest,value})
                $fatal(1,"pc=%h x%0d=%h expected x%0d=%h",pc,rd,wb_data,dest,value);
            if (wr_mem && store_data!==value) $fatal(1,"bad store data at %h",pc);
            $display("pc=%h instr=%h we=%b rd=%0d wb=%h store=%b",pc,instr,wb_we,rd,wb_data,store_commit);
            @(posedge clk); #1;
            if (pc!==next_pc) $fatal(1,"next pc=%h expected=%h",pc,next_pc);
            if (dest!=0 && dut.cpu.rf.regs[dest]!==value) $fatal(1,"writeback failed");
            cycles=cycles+1;
            @(negedge clk);
        end
    endtask

    task automatic restart;
        begin
            rst=1;
            @(posedge clk); #1;
            if (pc!==0 || wb_we!==0 || mem_valid!==0) $fatal(1,"reset failed");
            @(negedge clk); rst=0;
        end
    endtask

    task automatic expect_stop(input logic [31:0] p, input logic [3:0] why);
        begin
            repeat(2) begin
                #2;
                if ({pc,trap,cause,wb_we,store_commit}!=={p,1'b1,why,2'b00})
                    $fatal(1,"trap pc=%h cause=%d expected pc=%h cause=%d",pc,cause,p,why);
                @(posedge clk); #1;
                if (pc!==p || dut.u_dmem.ram[0]!==32'h123480ff)
                    $fatal(1,"trap modified PC or RAM");
                @(negedge clk);
            end
        end
    endtask

    task automatic fault_case(input logic [31:0] instruction, input logic [3:0] why);
        begin
            dut.u_imem.rom[0]=instruction;
            restart();
            expect_stop(0,why);
        end
    endtask

    initial begin
        $dumpfile("cpu.vcd"); $dumpvars(0,rv32i_tb);
        restart();
        // Original program.hex. Each row gives PC, next PC, rd, data, store.
        tick(0,4,5,10,0);
        tick(4,8,6,20,0);
        tick(8,12,7,30,0);
        tick(12,16,0,30,1);
        if (dut.u_dmem.ram[0]!==30) $fatal(1,"SW failed");
        tick(16,20,8,30,0);
        tick(20,20,0,0,0);
        tick(20,20,0,0,0);
        $display("PASS demo: x5=10 x6=20 x7=30 RAM[0]=30 x8=30 PC=0x14");
        if ($test$plusargs("demo")) $finish;

        // Test-only ROM patches after the demo. Disk file stays unchanged.
        dut.u_imem.rom[0]=32'h00200093; // addi x1,x0,2
        dut.u_imem.rom[1]=32'hfff08093; // addi x1,x1,-1
        dut.u_imem.rom[2]=32'hfe009ee3; // bne x1,x0,-4
        dut.u_imem.rom[3]=32'h0080016f; // jal x2,+8
        dut.u_imem.rom[4]=32'hffffffff; // must skip
        dut.u_imem.rom[5]=32'h02100193; // addi x3,x0,33
        dut.u_imem.rom[6]=32'h00018267; // jalr x4,0(x3) -> 32
        dut.u_imem.rom[7]=32'hffffffff;
        dut.u_imem.rom[8]=32'h123452b7; // lui x5,0x12345
        dut.u_imem.rom[9]=32'h00001317; // auipc x6,1
        dut.u_imem.rom[10]=32'h0ff0000f; // fence
        dut.u_imem.rom[11]=32'hfff00013; // ignored x0 write
        restart();
        tick(0,4,1,2,0); tick(4,8,1,1,0); tick(8,4,0,0,0);
        tick(4,8,1,0,0); tick(8,12,0,0,0); tick(12,20,2,16,0);
        tick(20,24,3,33,0); tick(24,32,4,28,0);
        tick(32,36,5,32'h12345000,0); tick(36,40,6,32'h1024,0);
        tick(40,44,0,0,0); tick(44,48,0,0,0);
        $display("PASS control flow, links, U-type, FENCE and x0");

        dut.u_imem.rom[0]=32'hfff00093; // x1=-1
        dut.u_imem.rom[1]=32'h00102023; // sw x1,0(x0)
        dut.u_imem.rom[2]=32'h08000113; // x2=128
        dut.u_imem.rom[3]=32'h002000a3; // sb x2,1(x0)
        dut.u_imem.rom[4]=32'h00100183; // lb x3,1(x0)
        dut.u_imem.rom[5]=32'h00104203; // lbu x4,1(x0)
        dut.u_imem.rom[6]=32'h00001283; // lh x5,0(x0)
        dut.u_imem.rom[7]=32'h00005303; // lhu x6,0(x0)
        dut.u_imem.rom[8]=32'h000013b7; // lui x7,1
        dut.u_imem.rom[9]=32'h23438393; // addi x7,x7,0x234
        dut.u_imem.rom[10]=32'h00701123; // sh x7,2(x0)
        dut.u_imem.rom[11]=32'h00002403; // lw x8,0(x0)
        restart();
        tick(0,4,1,'1,0); tick(4,8,0,'1,1); tick(8,12,2,128,0);
        tick(12,16,0,128,1); tick(16,20,3,32'hffffff80,0);
        tick(20,24,4,128,0); tick(24,28,5,32'hffff80ff,0);
        tick(28,32,6,32'h80ff,0); tick(32,36,7,4096,0);
        tick(36,40,7,32'h1234,0); tick(40,44,0,32'h1234,1);
        tick(44,48,8,32'h123480ff,0);
        $display("PASS all eight load/store operations");

        fault_case(32'hffffffff,2); // illegal
        fault_case(32'h00000073,11); // ECALL
        fault_case(32'h00100073,3); // EBREAK
        fault_case(32'h002000ef,0); // JAL +2: suppress link
        fault_case(32'h00102083,4); // LW address 1
        fault_case(32'h10002083,5); // LW address 256
        fault_case(32'h000020a3,6); // SW address 1
        fault_case(32'h10002023,7); // SW address 256
        dut.u_imem.rom[0]=32'h1000006f; // jump outside ROM
        restart(); tick(0,256,0,0,0); expect_stop(256,1);
        $display("PASS 9 fault scenarios; %0d successful instruction cycles",cycles);
        $finish;
    end
endmodule
