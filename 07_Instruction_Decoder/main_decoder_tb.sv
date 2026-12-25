`timescale 1ns/1ps
module main_decoder_tb;
    logic [31:0] instr;
    wire [4:0] rs1, rs2, rd;
    wire [2:0] funct3, imm_sel;
    wire [3:0] alu_op;
    wire [1:0] a_sel, wb_sel;
    wire use_imm, reg_write, mem_valid, mem_store, branch, jump, jalr;
    wire fence, ecall, ebreak, illegal;
    wire [31:0] imm;
    integer tests,i;
    main_decoder dut(.*);
    imm_gen ig(.bits(instr[31:7]),.imm_sel(imm_sel),.imm(imm));
    // Control flags in order: immediate, write, memory, store, branch,
    // jump, indirect, fence, environment call, breakpoint, illegal.
    localparam logic [10:0] IMM=1024, WR=512, MEM=256, ST=128,
        BR=64, JMP=32, IND=16, FENCE=8, CALL=4, BREAKPT=2, BAD=1;
    task automatic check(input logic [31:0] word, input logic [2:0] fmt,
        input logic [3:0] op, input logic [1:0] src,wb,
        input logic [10:0] flags);
        begin
            instr=word; #10;
            if ({rs1,rs2,rd,funct3} !== {word[19:15],word[24:20],word[11:7],word[14:12]} ||
                {imm_sel,alu_op,a_sel,wb_sel} !== {fmt,op,src,wb} ||
                {use_imm,reg_write,mem_valid,mem_store,branch,jump,jalr,
                 fence,ecall,ebreak,illegal} !== flags)
                $fatal(1,"decode mismatch word=%h vector=%0d",word,tests);
            tests=tests+1;
        end
    endtask
    task automatic reject(input logic [31:0] w);
        begin check(w,0,0,0,0,BAD); end
    endtask
    initial begin
        $dumpfile("main_decoder.vcd"); $dumpvars(0,main_decoder_tb);
        tests=0;
        // First six words of the memory lab.
        check(32'h00a00293,1,0,0,0,IMM|WR);
        if(imm!==10) $fatal(1,"addi 10");
        check(32'h01400313,1,0,0,0,IMM|WR);
        if(imm!==20) $fatal(1,"addi 20");
        check(32'h006283b3,0,0,0,0,WR);
        check(32'h00702023,2,0,0,0,IMM|MEM|ST);
        check(32'h00002403,1,0,0,1,IMM|WR|MEM);
        check(32'h0000006f,5,0,1,2,IMM|WR|JMP);
        check(32'hfff00293,1,0,0,0,IMM|WR);
        if(imm!==32'hffffffff) $fatal(1,"addi -1");
        check(32'hfe208ee3,3,0,1,0,IMM|BR);
        if(imm!==32'hfffffffc) $fatal(1,"branch -4");
        for(i=0;i<8;i=i+1) begin
            check(32'h33|(i<<12),0,{1'b0,i[2:0]},0,0,WR);
            check(32'h13|(i<<12),1,{1'b0,i[2:0]},0,0,IMM|WR);
            if(i==0 || i==1 || i==2 || i==4 || i==5)
                check(32'h03|(i<<12),1,0,0,1,IMM|WR|MEM);
            else reject(32'h03|(i<<12));
            if(i<3) check(32'h23|(i<<12),2,0,0,0,IMM|MEM|ST);
            else reject(32'h23|(i<<12));
            if(i!=2 && i!=3) check(32'h63|(i<<12),3,0,1,0,IMM|BR);
            else reject(32'h63|(i<<12));
            if(i==0) check(32'h67,1,0,0,2,IMM|WR|JMP|IND);
            else reject(32'h67|(i<<12));
            reject(32'h02000033|(i<<12)); // RV32M unsupported
        end
        check(32'h40000033,0,8,0,0,WR);
        check(32'h40005033,0,13,0,0,WR);
        check(32'h40005013,1,13,0,0,IMM|WR);
        check(32'habcd0137,4,0,2,0,IMM|WR);
        check(32'habcd0117,4,0,1,0,IMM|WR);
        check(32'h0ff0000f,0,0,0,0,FENCE);
        check(32'h73,0,0,0,0,CALL);
        check(32'h00100073,0,0,0,0,BREAKPT);
        reject(0); reject('1); reject(32'h1073); reject(32'h100f);
        reject(32'h02001013); reject(32'h02005013);
        $display("PASS main_decoder %0d",tests); $finish;
    end
endmodule
