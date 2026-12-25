# Stage 17 | Five-stage RV32I teaching processor

Extract 09_Pipeline beside 08_Single_Cycle_CPU and open a CMD terminal there. All source is included. No edits to earlier labs or VS Code settings are needed. Adjust the two D: paths in run_pipeline.cmd only if you moved OSS CAD Suite.

    run_pipeline.cmd
    run_pipeline.cmd demo
    gtkwave pipeline.vcd
    run_pipeline.cmd hazards
    gtkwave pipeline.vcd

Close GTKWave before rewriting the same VCD. The first command runs both testbenches plus RTL lint and generic synthesis. The optional modes run shorter simulations only. The hazards mode starts with the demo. Each simulation replaces pipeline.vcd. Saved examples are in verification. Some Icarus versions print constant-select sensitivity notices for always_comb. The expected summaries are in verification/regression.txt and unit.txt.

## Integration

rtl.f lists the synthesizable files. The top is rv32i_pipe with clk and active-high synchronous rst. It includes separate 256-byte instruction and data memories. program.hex is loaded relative to the working directory. reference/ contains only the old single-cycle wrappers used for comparison. Both CPUs instantiate the same earlier lab modules with separate state. Never compile extra copies of earlier labs or use the old single-file build task.

| Stage | Work | Register after stage |
|---|---|---|
| IF | Read instruction at pc_if, default PC+4 | d (IF/ID) |
| ID | Decode, read registers with WB bypass, generate immediate | x (ID/EX) |
| EX | Forward operands, compare, execute and resolve target | m (EX/MEM) |
| MEM | Load or commit store, check faults | w (MEM/WB) |
| WB | Write register and report retirement | Architectural state |

A PC value is meaningful only when its stage is valid. wb_we indicates a real register write. retire includes stores, branches and instructions targeting x0. A store changes RAM in MEM, one edge before its WB trace. Load-use detection holds PC and d while clearing x. Older instructions advance. A taken transfer clears d and x and redirects fetch. Forwarding controls 0, 1 and 2 select captured data, WB and MEM respectively. MEM wins a double match. EX receives forwarded store data, branch operands and JALR base. Register x0 never forwards. The explicit WB-to-ID path handles simultaneous writeback and decode.

## GTKWave lab

Use pipeline_tb. Add clk, rst, pc_if, pc_id, pc_ex, pc_mem, pc_wb, valid_id, valid_ex, valid_mem, retire, wb_we, wb_rd, wb_data, forward_a, forward_b, stall, flush, store_commit, trap, trap_pc and cause. Display PCs and data in hex. These times apply to pipeline_tb only.

- At 54 ns the ADD at PC 8 is in EX. forward_a=1 selects 10 from WB and forward_b=2 selects 20 from MEM.
- At 76–86 ns the JAL at 0x14 redirects. The store and load are older and are preserved. At the 96 ns rising edge x8 receives 0x1e. At 106 ns the first JAL retires. Fetch may already be processing another iteration.
- In hazards mode the three stall windows are 156–166, 196–206 and 226–236 ns. Compare pc_if and valid_ex across each rising edge. At 246–256 ns BEQ redirects past a store and an illegal instruction. EBREAK ends this test intentionally.
- The six-instruction demo needs 10 active cycles including fill. No frequency or speedup claims follow from the simulated clock.

## Verification

hazard_tb checks both source ports, priority, disabled sources and x0 across register pairs. pipeline_tb clocks the single-cycle reference once per retirement. It checks PC, writes, store transactions and final register and RAM contents. Directed checks also verify expected values, stall counts, redirect and fault ordering. Sixteen deterministic ALU streams stress dependencies. Shared blocks mean this comparison cannot detect every common RTL bug. This is not an ISA compliance suite.

The design assumes asynchronous zero-wait reads and synchronous writes. RAM is not cleared on reset. An older WB may finish when MEM detects an exception. A fault suppresses the failing operation and younger work, and latches trap_pc and cause until reset. Cause codes 0/1/2/3/4/5/6/7/11 denote target alignment, fetch access, illegal, breakpoint, load alignment, load access, store alignment, store access and ECALL. FENCE has no outstanding memory operations to drain. No CSR handler, interrupts, cache, compressed instructions or memory waits.

## Run a different program

Back up program.hex. Supply 64 eight-digit instruction words with NOP padding (00000013). program.S documents the default first six words and is not assembled automatically. Use these commands in activated OSS CAD CMD. The trace bench does not patch the ROM or assume register values.

    iverilog -g2012 -s trace_tb -o trace.vvp -f rtl.f tb/trace_tb.sv
    vvp trace.vvp +cycles=100
    gtkwave trace.vcd

Restore the supplied program.hex before running the self-checking tests. For synthesis use yosys -s synth.ys from this folder. The synthesis report is generic and has no FPGA timing constraints.
