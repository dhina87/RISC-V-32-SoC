`timescale 1ns/1ps
// In-order five-stage RV32I teaching processor. Separate zero-wait memories.
module rv32i_soc(
    input wire rx, input wire [31:0] gpio_in,
    output wire tx,timer_irq, output wire [31:0] gpio_out,gpio_oe,
    input logic clk,rst,
    output logic [31:0] pc_if,pc_id,pc_ex,pc_mem,pc_wb,
    output logic valid_id,valid_ex,valid_mem,retire,
    output logic stall,flush,
    output logic [1:0] forward_a,forward_b,
    output logic wb_we,
    output logic [4:0] wb_rd,
    output logic [31:0] wb_data,
    output logic store_commit,
    output logic [31:0] store_addr,store_data,
    output logic trap,
    output logic [3:0] cause,
    output logic [31:0] trap_pc,
    output logic [63:0] cycles_count,instret_count,stall_count,flush_count,branch_count,taken_count,load_count,store_count,forward_count
);
    typedef struct packed {
        logic v,fetch_err;
        logic [31:0] pc,ins;
    } ifid_t;
    typedef struct packed {
        logic v,fetch_err,illegal,ecall,ebreak;
        logic [31:0] pc,r1,r2,imm;
        logic [4:0] rs1,rs2,rd;
        logic [2:0] f3;
        logic [3:0] op;
        logic [1:0] asel,wb;
        logic use_i,we,req,store,branch,jump,jalr;
    } idex_t;
    typedef struct packed {
        logic v,err;
        logic [3:0] why;
        logic [31:0] pc,result,data;
        logic [4:0] rd;
        logic [2:0] f3;
        logic we,req,store;
    } exmem_t;
    typedef struct packed {
        logic v,we;
        logic [31:0] pc,data;
        logic [4:0] rd;
    } memwb_t;

    ifid_t d;
    idex_t x;
    exmem_t m;
    memwb_t w;
    wire [31:0] instr,imm,r1,r2,a,b,alu_result,target,src1,src2,load_data;
    wire [4:0] rs1,rs2,rd;
    wire [2:0] funct3,imm_sel;
    wire [3:0] alu_op;
    wire [1:0] a_sel,wb_sel;
    wire use_imm,reg_write,mem_valid,mem_store,branch,jump,jalr,unused_fence;
    wire ecall,ebreak,illegal,fetch_err,bad_op,taken,data_fault;
    wire unused_z,unused_n,unused_c,unused_b,unused_v;
    wire load_use,halt_now;

    // IF. A stall holds both PC and IF/ID. Redirect discards two younger slots.
    pc32 pc_reg(.clk(clk),.rst(rst),.stall(stall || trap || halt_now),
        .redirect(flush),.target(target),.pc(pc_if));
    imem u_imem(.pc(pc_if),.instr(instr),.fault(fetch_err));

    // ID. Explicit writeback bypass covers WB and ID in the same cycle.
    main_decoder dec(.instr(d.ins),.fence(unused_fence),.*);
    imm_gen ig(.bits(d.ins[31:7]),.imm_sel(imm_sel),.imm(imm));
    regfile32 rf(.clk(clk),.rst(rst),.we(wb_we),.rs1(rs1),.rs2(rs2),
        .rd(wb_rd),.wd(wb_data),.rd1(r1),.rd2(r2));
    wire [31:0] read1 = wb_we && rs1==wb_rd ? wb_data : r1;
    wire [31:0] read2 = wb_we && rs2==wb_rd ? wb_data : r2;
    wire uses1 = !illegal && (branch || mem_valid || jalr ||
                  d.ins[6:0]==7'h33 || d.ins[6:0]==7'h13);
    wire uses2 = !illegal && (branch || mem_store || d.ins[6:0]==7'h33);

    hazard_unit hazards(.id_valid(d.v),.uses1(uses1),.uses2(uses2),
        .ex_load(x.v && x.req && !x.store),.mem_producer(m.v && m.we && !m.req),
        .wb_producer(wb_we),.id_rs1(rs1),.id_rs2(rs2),.ex_rs1(x.rs1),.ex_rs2(x.rs2),
        .ex_rd(x.rd),.mem_rd(m.rd),.wb_rd(wb_rd),.load_use(load_use),
        .forward_a(forward_a),.forward_b(forward_b));

    // EX. Forward before operand selection, including branch, store and JALR.
    assign src1 = forward_a==2 ? m.result : forward_a==1 ? wb_data : x.r1;
    assign src2 = forward_b==2 ? m.result : forward_b==1 ? wb_data : x.r2;
    assign a = x.asel==1 ? x.pc : x.asel==2 ? 0 : src1;
    assign b = x.use_i ? x.imm : src2;
    alu32 alu(.a(a),.b(b),.op(x.op),.result(alu_result),.zero(unused_z),
        .negative(unused_n),.carry(unused_c),.borrow(unused_b),
        .overflow(unused_v),.invalid(bad_op));
    branch_unit cmp(.branch(x.branch),.funct3(x.f3),.a(src1),.b(src2),.taken(taken));
    assign target = x.jalr ? (alu_result & 32'hffff_fffe) : alu_result;
    wire redirect = x.jump || taken;
    wire ex_err = x.fetch_err || x.illegal || bad_op || x.ecall || x.ebreak ||
                  (redirect && target[1:0]!=0);
    wire [3:0] ex_cause = x.fetch_err ? 1 : (x.illegal || bad_op) ? 2 :
                          x.ebreak ? 3 : x.ecall ? 11 : 0;
    assign flush = !rst && !trap && !halt_now && x.v && !ex_err && redirect;
    assign stall = !rst && !trap && !halt_now && !flush && load_use;

    // MEM. A fault is resolved here, before any younger instruction can commit.
    wire access_ok = m.v && m.req && !m.err && !rst && !trap;
    soc_bus fabric(.rst(rst),.rx(rx),.tx(tx),.timer_irq(timer_irq),.gpio_in(gpio_in),.gpio_out(gpio_out),.gpio_oe(gpio_oe),.clk(clk),.valid(access_ok),.store(m.store),.funct3(m.f3),
        .addr(m.result),.wdata(m.data),.rdata(load_data),.fault(data_fault));
    assign store_commit = access_ok && m.store && !data_fault;
    assign store_addr=m.result;
    assign store_data=m.data;
    assign halt_now = m.v && (m.err || data_fault);
    wire [3:0] mem_cause = m.store ? (m.result[31:8]!=0 ? 7 : 6) :
                                     (m.result[31:8]!=0 ? 5 : 4);

    // WB. An older write may finish on the edge that records a younger trap.
    assign retire = w.v && !rst && !trap;
    assign wb_we = retire && w.we && w.rd!=0;
    assign wb_rd=w.rd;
    assign wb_data=w.data;
    assign pc_id=d.pc;
    assign pc_ex=x.pc;
    assign pc_mem=m.pc;
    assign pc_wb=w.pc;
    assign valid_id=d.v;
    assign valid_ex=x.v;
    assign valid_mem=m.v;

    always_ff @(posedge clk) begin
        if (rst) begin
            d<='0; x<='0; m<='0; w<='0;
            trap<=0; cause<=0; trap_pc<=0;
        end else if (trap || halt_now) begin
            d<='0; x<='0; m<='0; w<='0;
            if (halt_now) begin
                trap<=1; trap_pc<=m.pc; cause<=m.err ? m.why : mem_cause;
            end
        end else begin
            w.v<=m.v; w.pc<=m.pc; w.rd<=m.rd; w.we<=m.we;
            w.data<=m.req && !m.store ? load_data : m.result;
            m.v<=x.v; m.pc<=x.pc; m.err<=ex_err; m.why<=ex_cause;
            m.result<=x.wb==2 ? x.pc+4 : alu_result;
            m.data<=src2; m.rd<=x.rd; m.f3<=x.f3;
            m.we<=x.we; m.req<=x.req; m.store<=x.store;
            if (flush) d<='0;
            else if (!stall) begin
                d.v<=1; d.pc<=pc_if; d.ins<=instr; d.fetch_err<=fetch_err;
            end
            if (flush || stall) x<='0;
            else begin
                x.v<=d.v; x.pc<=d.pc; x.fetch_err<=d.fetch_err;
                x.illegal<=illegal; x.ecall<=ecall; x.ebreak<=ebreak;
                x.r1<=read1; x.r2<=read2; x.imm<=imm;
                x.rs1<=uses1 ? rs1 : 0; x.rs2<=uses2 ? rs2 : 0;
                x.rd<=rd; x.f3<=funct3; x.op<=alu_op; x.asel<=a_sel; x.wb<=wb_sel;
                x.use_i<=use_imm; x.we<=reg_write; x.req<=mem_valid;
                x.store<=mem_store; x.branch<=branch; x.jump<=jump; x.jalr<=jalr;
            end
        end
    end

    // Read-only instrumentation. No feedback into pipeline control.
    perf_counters counters(
        .active(!trap), .ex_branch(x.v && x.branch), .ex_taken(x.v && taken),
        .ex_load(x.v && x.req && !x.store), .ex_store(x.v && x.store),
        .ex_forwarded({1'b0,forward_a!=0}+{1'b0,forward_b!=0}), .*);
endmodule
