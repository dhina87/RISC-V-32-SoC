# RV32I memory lab

Run run_memory.cmd in this folder from Windows CMD. The script uses D:\oss-cad-suite. Open gtkwave imem.vcd and gtkwave dmem.vcd separately. Synthesis logs are imem.log and dmem.log.

Both memories use byte addresses 0x00 through 0xFF in independent spaces. This is a small teaching configuration. Reads are combinational. Register writes from loads and PC changes must be suppressed on faults by the future controller. RAM has no initialization or reset. Keep valid low during reset. Halfword accesses must be even, and word addresses must be multiples of four. The lab rejects misalignment with fault=1 and zero read data. Faulting stores do nothing.

## Instruction fetch
Display pc, instr (hex) and fault. Each program.hex line is a 32-bit word. The first 60 ns fetch the following six instructions in order. Remaining slots are NOPs. The bench checks encodings only. It does not execute the code. Changing the program requires changing expected words in imem_tb.sv.

    addi x5, x0, 10
    addi x6, x0, 20
    add  x7, x5, x6
    sw   x7, 0(x0)
    lw   x8, 0(x0)
    jal  x0, 0

## Data access
Connect addr to the ALU effective address, wdata to the second register value, and rdata to the write-back mux. Assert valid for loads and stores only. Set store for writes. Stores commit on rising edges. Use funct3 from instruction bits 14:12. For loads 000/001/010/100/101 mean LB/LH/LW/LBU/LHU. For stores 000/001/010 mean SB/SH/SW.

Display clk, valid, store, funct3, addr, wdata, rdata and fault. Use hex for data. The first word 80017F80 stores bytes 80 7F 01 80 in increasing address order. At 12/22 ns compare FFFFFF80 with 00000080. At 32/42 ns compare FFFF8001 with 00008001. At 82 ns the merged word is 1234AA80. At 92 ns the misaligned store faults. At 102 ns the original merged word remains intact.

The reference model uses individual bytes. It exercises every low address and all eight funct3 values for both directions, then checks for high-address aliasing.
