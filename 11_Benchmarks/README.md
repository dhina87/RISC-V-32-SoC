# Stage 21 | RV32I workload benchmarks

Extract 11_Benchmarks beside 10_Performance_Analysis. Run .\run_bench.cmd in the VS Code CMD terminal. The script assumes D:\oss-cad-suite. Close Excel and GTKWave before rerunning. The script writes benchmarks.csv, bench.vcd and synthesis.log. Open the CSV using start "" benchmarks.csv. Compare with verification/expected.csv and verification/comparison.png. The measured reference came from Icarus Verilog on Linux.

## Experiment 1 · Same program result, different schedule

Both loops sum 64 words containing 1 through 64, with a byte pointer in x1. The testbench preloads RAM without charging initialization cycles. The independent pointer increment fills the gap between the load and its consumer. The loop branch uses the updated pointer in both versions.

| Original (load_use.S) | Scheduled (scheduled.S) |
|---|---|
| lw x2,0(x1) | lw x2,0(x1) |
| add x3,x3,x2 | addi x1,x1,4 |
| addi x1,x1,4 | add x3,x3,x2 |
| bne x1,x4,loop | bne x1,x4,loop |

Both return x3 = 2080. The 64 fewer cycles represent 14.19% of 451. At equal clock frequency the speedup is 451/387 = 1.1654x. This is a comparison of two instruction schedules on the same hardware.

## Other tests

- independent and dependent each run 64 iterations with eight ADDIs. The first increments eight different registers. The second increments the same register eight times. Compare forwarded_operands and stalls.
- branch runs a 128-iteration countdown. It has 127 taken branches.
- fibonacci computes F(40) = 102334155.
- bubble_sort sorts the first 16 words from descending to ascending order. All 16 outputs are checked.

## Verification and accounting

The Stage 20 RTL is unchanged. The bench reloads both ROMs from programs/*.hex and initializes both RAMs before each run. program.hex is just the startup image. Python is optional. Running python build_programs.py regenerates the paired assembly listings and hex files from the generator, overwriting those files. Editing a listing alone does not change execution.

Each instruction retirement is compared against the included single-cycle reference, including register writes and stores. Final registers and RAM, expected algorithm results and cycle accounting are checked. The single-cycle CPU is retirement-driven and shares RTL blocks. This is a functional cross-check, not a wall-clock speed comparison or full ISA compliance suite.

All programs terminate with EBREAK, which is excluded from retired instructions. For these programs cycles = retired + 4 fill cycles + stalls + 2 times redirects. This relation depends on the chosen stop condition. CPI = cycles/retired, IPC = retired/cycles, efficiency = 100 times IPC for a single-issue CPU. Forwarding counts operands. Each reset starts a new measurement.

For GTKWave open bench.vcd, expand bench_tb and append clk, rst, pc_if, pc_ex, stall, flush, forward_a, forward_b, cycles_count, instret_count and stall_count. Compare the third and fourth runs separated by reset pulses. The runner executes RTL lint and generic synthesis. No FPGA frequency or physical power is measured.
