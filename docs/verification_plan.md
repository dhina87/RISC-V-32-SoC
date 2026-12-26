# Verification and regression

Run each script from its own numbered directory. These are recorded local checks. The repository does not require a hosted CI service to run them.

| Directory | CMD script | Expected evidence |
|---|---|---|
| 09_Pipeline | run_pipeline.cmd | Hazard, pipeline and trace tests |
| 10_Performance_Analysis | run_perf.cmd | 30 programs and results.csv |
| 11_Benchmarks | run_bench.cmd | Seven programs, 3,141 retirements |
| 12_Timing | run_timing.cmd | Internal timing target met |
| 13_UART | run_uart.cmd | 256 loopback bytes, 258 good independent frames and negative tests |
| 14_GPIO | run_gpio.cmd | 2,727 transfers and 32 pin checks |
| 15_Timer | run_timer.cmd | 643 transfers and 163 timing cases |
| 16_SoC | run_soc.cmd | Bus isolation, five CPU fault cases, assembly demo and timing |
| 17_Firmware | run_firmware.cmd | C compilation, UART, GPIO, timer, stack, lint and synthesis |

## Evidence

The benchmark bench compares retirement against a single-cycle CPU and checks end state. Both cores share modules, so this comparison cannot establish independent ISA conformance. Compare the generated CSV files with the [counter baseline](../10_Performance_Analysis/verification/expected.csv) and [benchmark baseline](../11_Benchmarks/verification/expected.csv).

The [SoC bench](../16_SoC/tb/soc_tb.sv) decodes TX at bit centers and checks a 25,000-clock interval. The [fault bench](../16_SoC/tb/fault_tb.sv) verifies retirement of an older write and suppression of a younger store. The [firmware bench](../17_Firmware/tb/firmware_tb.sv) checks RAM signatures, return code and stack restoration. An unexpected trap, timeout, comparison failure or nonzero tool exit needs investigation.

## Remaining coverage

Physical I/O, board clocking, privileged interrupts, external memory wait states and full ISA compliance are outside these tests.
