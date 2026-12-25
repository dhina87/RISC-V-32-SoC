# Stage 15 | Single-cycle RV32I teaching CPU

Extract 08_Single_Cycle_CPU beside 07_Instruction_Decoder. Open this folder in VS Code or use your existing repository workspace. No other project folders are required. In a Windows Command Prompt terminal, enter this directory. If OSS CAD Suite is installed elsewhere, edit both D: paths in run_cpu.cmd.

1. Run run_cpu.cmd for the full regression, lint and generic synthesis. The bench starts with program.hex and then patches simulation ROM only for tests. It does not modify the disk file.
2. Run run_cpu.cmd demo for just the sample program. It stops after observing two iterations of the terminal jump. Each run replaces cpu.vcd and synthesis.log.
3. Run gtkwave cpu.vcd. Expand rv32i_tb. Add clk, rst, pc, instr, wb_we, rd, wb_data, addr, mem_valid, store_commit, store_data, load_data, trap and cause. Use hex for buses. Zoom to 0–80 ns. Probe before rising edges for pending writes. After an edge the bus already shows the next instruction.
4. Inspect synthesis.log for the final check and statistics. Icarus versions may report constant-select sensitivity notices for always_comb. The regression fails on a mismatch with $fatal. Do not treat errors as notices.

## Demo reference

Reset is high on the 5 ns rising edge and released at 10 ns. PC and instruction below are sampled just before the commit edge. Only interpret rd and wb_data when wb_we=1. addr is also the raw ALU result.

| Edge ns | PC hex | Instruction | Committed effect |
|---|---|---|---|
|15|00|addi x5,x0,10|x5=0A|
|25|04|addi x6,x0,20|x6=14|
|35|08|add x7,x5,x6|x7=1E|
|45|0C|sw x7,0(x0)|RAM word 0=1E|
|55|10|lw x8,0(x0)|x8=1E|
|65,75|14|jal x0,0|PC remains 14, no x0 write|

## Wiring and ownership

The self-contained rtl directory includes nine modules from the earlier labs. Compile rtl.f only to avoid duplicate definitions. rv32i_top connects imem, rv32i_core and dmem. The core holds the PC, register file, decoder (including alu_decoder), immediate generator, comparator and ALU. synth.ys reads only hardware. The testbench is simulation-only.

- imem returns the instruction at pc. The decoder sends register indices to the two read ports. The immediate generator receives bits 31:7.
- ALU A selects rs1 data, PC or zero. ALU B selects rs2 data or the immediate. Branch comparisons use both original register values. A taken branch or JAL targets PC+offset. JALR targets (rs1+offset) with bit 0 cleared.
- Data memory takes the effective address, original rs2 data and funct3. mem_store is a request. Only store_commit denotes an accepted write. The memory itself blocks invalid writes. Avoid using trap to gate mem_valid because data_fault depends on that request.
- Writeback selects ALU result, load value or PC+4. Reset, trap and x0 suppress writeback.

## Scope

Separate 256-byte memories, address range 0..255 each. Reads are combinational, stores and register updates occur at a rising edge. Reset sets PC and writable registers to zero. RAM is not cleared. Store before loading. FENCE retires as a no-op in this design with no pending transactions. Faults freeze PC until reset while inputs remain unchanged. No privileged trap handler, CSRs, interrupts, compressed instructions, multiply/divide, bus wait states or pipeline. Cause is meaningful only with trap high.

| Cause | Meaning |
|---|---|
|0|Misaligned taken target|
|1|Instruction access fault|
|2|Illegal instruction|
|3|Breakpoint|
|4 / 5|Misaligned load / load access fault|
|6 / 7|Misaligned store / store access fault|
|11|ECALL, machine-mode convention|

The 10 ns clock is test stimulus. Generic synthesis gives no device timing guarantee. The tests are directed, not an ISA compliance suite.

## Manual commands in an activated OSS CAD CMD terminal

    iverilog -g2012 -Wall -s rv32i_tb -o cpu.vvp -f rtl.f tb/rv32i_tb.sv
    vvp cpu.vvp
    vvp cpu.vvp +demo
    set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
    verilator_bin.exe --lint-only -Wall --top-module rv32i_top -f rtl.f
    yosys -s synth.ys > synthesis.log

program.S documents the first six words of program.hex. The ROM file contains 64 hexadecimal instruction words, one per line, with NOP padding. The runner does not assemble program.S. For a new program, replace the hex words and adapt the expected sequence in tb/rv32i_tb.sv. Restore the original hex to rerun the supplied tests.
