# RV32I instruction decoding

Run run_decoder.cmd in this directory from CMD. The script expects D:\oss-cad-suite. Each module gets its own simulation, VCD and synthesis log. Begin with gtkwave main_decoder.vcd. All logic is combinational. Delays in the tests simply space out vectors.

## Connections for single-cycle integration

- main_decoder instantiates alu_decoder. Supply instr from imem. Connect imm_gen.bits to instr[31:7] and use imm_sel from main_decoder.
- imm_sel 0/1/2/3/4/5 selects zero/I/S/B/U/J. The B and J values already include the low zero. Add them directly to PC. Shift immediates retain the upper I bits. The ALU uses b[4:0].
- Connect rs1, rs2 and rd to regfile32. These are raw fields, not source-valid flags. For example, rs2 on ADDI is part of the immediate.
- a_sel 0/1/2 selects register data 1, PC or zero. use_imm selects the immediate instead of register data 2 on ALU input B. alu_op drives alu32.op. Addresses and targets use ADD.
- Feed both original register values to branch_unit.a and b, even while the ALU computes PC + offset. Supply branch and funct3. Redirect on jump or taken. For JALR clear bit 0 of the ALU result. With RV32I only, a taken target with bit 1 set is misaligned and needs a trap.
- Connect mem_valid, mem_store and funct3 to dmem. Use ALU result for address and register data 2 for store data.
- wb_sel 0/1/2 selects ALU result, load data or PC+4. reg_write requests a write. regfile32 ignores x0. Qualify write, memory and redirect enables with valid execution, reset and applicable fault checks. Handle memory faults before register writeback.
- Illegal encodings disable side effects. ECALL and EBREAK are separate requests for a future trap controller. FENCE is signalled for future ordering logic. No CSR, FENCE.I, M or compressed extension. No trap handling or execution in this lab.

## Waveforms
In main_decoder.vcd view instr and imm as hex, plus imm_sel, alu_op, a_sel, use_imm, wb_sel, reg_write, mem_valid, mem_store, branch, jump and illegal.

| Time (ns) | Instruction | Key observation |
|---|---|---|
|0–10|ADDI x5,x0,10|imm=0000000A|
|10–20|ADDI x6,x0,20|imm=00000014|
|20–30|ADD x7,x5,x6|use_imm=0|
|30–40|SW x7,0(x0)|mem_store=1, reg_write=0|
|40–50|LW x8,0(x0)|wb_sel=1|
|50–60|JAL x0,0|jump=1, wb_sel=2|
|60–70|ADDI x5,x0,-1|imm=FFFFFFFF, alu_op=0|
|70–80|BEQ x1,x2,-4|imm=FFFFFFFC, branch=1|

The standalone ALU test sweeps every combination of is_imm, funct3 and funct7. The immediate tests cover all I/S/B offsets and selected U/J boundaries and individual bits. The branch test includes disabled and reserved cases. The main test checks class-specific control signals and malformed instructions.
