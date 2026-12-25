# Performance and implementation results

[Verification plan](verification_plan.md) · [Architecture](architecture.md)

No measurements yet. The proposed 50 MHz system clock corresponds to a 20 ns period. It is a design goal.

| Metric | Measurement or calculation | Result |
| --- | --- | --- |
| FIFO regression | Passed tests / executed tests, depth and seed | Pending |
| CPU cycles per instruction | Measured cycles / retired instructions | Pending |
| APB latency | Setup plus access cycles, including waits | Pending |
| UART payload rate | Completed payload bytes / elapsed seconds | Pending |
| Synthesis resources | Cells by type or mapped LUTs, registers and RAM blocks | Pending |
| Timing | Worst setup and hold slack in ns, with target and constraints | Pending |

## How to collect results

1. Record the Git commit, tool versions, top module, parameters and exact commands.
2. Run the [functional tests](verification_plan.md) first. For CPU benchmarks specify the program, start and stop markers and whether reset and pipeline fill are excluded.
3. For an initial FIFO estimate, run the following from the project root once the RTL exists.

```powershell
yosys -p "read_verilog -sv rtl/peripherals/fifo/sync_fifo.sv; synth -top sync_fifo; check; stat"
```

4. Save a reviewed summary in reports/synthesis. Generic cell counts do not establish FPGA utilization or achievable clock speed.
5. For timing, select a device and speed grade or a cell library and corner. Constrain clocks and I/O, check unconstrained paths and record the timing stage and critical path in reports/timing.

A continuously busy 115200-baud 8N1 link carries at most 11,520 payload bytes per second at the nominal rate. Use this as a sanity check when interpreting measured throughput.
