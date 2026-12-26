# Stage 20 | Pipeline performance counters

Place this folder beside 09_Pipeline. In the VS Code CMD terminal run run_perf.cmd from this folder. The two tool paths assume D:\oss-cad-suite. Close results.csv and performance.vcd before rerunning. Results are per program, with run IDs starting at 0. Compare results.csv with verification/expected.csv.

The self-contained pipeline adds rtl/perf_counters.sv and output ports to rtl/rv32i_pipe.sv. There are no changes to the earlier project. Keep this compilation separate to avoid duplicate module names. The new 64-bit outputs are debug ports, not CPU-readable CSRs. The single-cycle reference is retirement driven for correctness, so its simulated elapsed time is unsuitable for speedup calculations.

- cycles_count includes pipeline fill and the last active edge before halt. Reset clears the counters. A latched trap freezes them.
- instret_count counts valid WB retirements including stores and jumps. CPI is cycles divided by retirements. IPC is the reciprocal. These ratios are calculated in simulation.
- stall_count and flush_count count interlock cycles and accepted redirects respectively. Redirects include jumps. A redirect is one event even if two slots are discarded.
- branch_count and taken_count count retired conditional branches only. load_count and store_count count retired memory instructions. forward_count counts forwarded EX operands of retired instructions, including store data, at most two per instruction. It excludes WB-to-ID bypass. Event metadata is delayed through MEM and WB.
- Run 0 is the six-instruction demo, 1 is the hazard test, 2 exercises control flow, 3 checks false stalls and 4 covers all memory widths. Runs 5–13 test faults. Runs 14–29 are seeded ALU streams. Fault cases are correctness checks, not representative performance workloads.
- In GTKWave open performance.vcd, expand perf_tb and append clk, rst, retire, stall, flush and the counter outputs. Inspect 0–110 ns for run 0. The first six instructions finish in ten active cycles. Performance under a real clock requires target-specific timing analysis.

The regression checks cycle, retirement, stall, redirect, conditional branch, taken, load and store counts across all runs and checks forwarding against the known demo count. It compares architectural results with the previous single-cycle design. Both CPUs share submodules.
