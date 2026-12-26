# RISC-V-32-SoC

A five-stage RV32I teaching processor in SystemVerilog with memory-mapped UART, GPIO and a programmable timer. The bare-metal C demo transmits **RV32I** through a simulated serial link, checks each returned byte, samples 32 GPIO pins and acknowledges a 1 ms timer event.

![Integrated SoC running the C demo](docs/images/soc_architecture.png)

## Run the C demo

From the repository root in an OSS CAD Suite Windows Command Prompt, run

```bat
cd 17_Firmware
run_firmware.cmd prebuilt
```

The prebuilt route needs no C compiler. Look for `RV32I` and `PASS C firmware`. To rebuild with RISC-V GCC, see the [setup guide](docs/getting_started.md). The [firmware guide](docs/firmware.md) covers the stack, ROM and expected RAM contents.

## Results

| Experiment | Observed result |
|---|---|
| Seven pipeline benchmarks | 3,141 retired instructions in 4,427 cycles, 1.4094 CPI |
| Load scheduling | 451 to 387 cycles for the same sum, 64 stalls eliminated |
| Assembly SoC demo | UART OK, GPIO 0x123456AA, 25,000 clocks per timer event |
| C firmware simulation | 304 bytes of code, 12,558 instructions retired in 25,048 cycles |
| ECP5-25K internal timing, Windows | 66.05 MHz pipeline and 47.52 MHz assembly SoC at a 25 MHz target |

The timing runs use different wrappers and fixed program images. The C demo has a larger ROM and has not been timed here. Physical board testing and external I/O constraints remain open.

## Explore the project

| Directory | What to inspect |
|---|---|
| 01–07 | Gates, combinational circuits, ALU, registers, memory and decoding |
| [08](08_Single_Cycle_CPU/) and [09](09_Pipeline/) | Single-cycle reference and pipelined CPU |
| [10](10_Performance_Analysis/), [11](11_Benchmarks/) and [12](12_Timing/) | Counters, workloads and FPGA timing |
| [13](13_UART/), [14](14_GPIO/) and [15](15_Timer/) | Independently tested peripherals |
| [16_SoC](16_SoC/) | Integrated assembly demo, fault tests and routed timing |
| [17_Firmware](17_Firmware/) | C sources, prebuilt ROM and integrated RTL |

Use one numbered directory per build. The stages preserve their own module versions. The root-level scaffolding belongs to the original proposal.

## Design and evidence

[Architecture](docs/architecture.md) · [Memory map](docs/memory_map.md) · [Registers](docs/register_map.md) · [Verification](docs/verification_plan.md) · [Performance](docs/performance.md) · [Timing](docs/timing_analysis.md)

The design uses a local zero-wait interconnect. Software polls the timer and UART. The core halts on traps and has no privileged interrupt handler. ISA certification and physical FPGA validation are outside the reported results.

Maintainer · Dhinakaran S
