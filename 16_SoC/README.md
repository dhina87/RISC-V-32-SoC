# Stage 26 | Five-stage RV32I teaching SoC
Extract 16_SoC beside 15_Timer. From the OSS CAD Suite Command Prompt in this directory run run_soc.cmd. It uses D:\oss-cad-suite, Icarus/VVP, Verilator, Yosys and nextpnr-ecp5. The ROM image is included. No compiler, board or Python installation is needed. Keep program.hex in the working directory when running tools. The earlier chapters are independent snapshots. Do not compile all chapters together.

## Integration
rv32i_soc is the integrated top, derived from the Stage 21 pipeline with the combined arithmetic block in alu32. The MEM stage drives soc_bus using its valid non-trapping request. The fabric selects one zero-wait slave, multiplexes read data and feeds faults into the pipeline's existing halt logic. Nine 64-bit performance counters remain available on the top ports. The address space below uses byte addresses. The ROM is a separate instruction port.

| Address | Function |
|---|---|
| Instruction 0x0000–0x00ff | 64 words initialized from program.hex |
| Data 0x0000–0x00ff | 256 bytes RAM, aligned byte/halfword/word operations, initialize before reading |
| 0x0100 | UART DATA, write low byte to TX, read consumes oldest RX byte or returns zero if empty |
| 0x0104 | UART STATUS, bits 0 TX ready, 1 RX full, 2 overrun, 3 framing error. Write ones to clear bits 2 and 3 |
| 0x0200 / 204 / 208 | GPIO sampled pins / output / direction (1 drives) |
| 0x020c / 210 / 214 | GPIO set / clear / toggle, write ones |
| 0x0300 | Timer CTRL bits 0 enable, 1 periodic, 2 IRQ enable |
| 0x0304 / 308 / 30c / 310 | Prescaler / compare / count (RO) / pending (write 1 to clear) |

All peripheral accesses require aligned LW/SW. Unsupported MMIO operations, invalid addresses and busy TX writes cause access faults. Poll TX ready first. A second RX byte while full sets overrun and preserves the first byte unless simultaneously read. Timing assumes 25 MHz, 115200 baud 8N1. GPIO pins use the separate gpio_pads module only at the boundary. No board pin assignments are provided. Only use external drivers on input pins.

## Demo and verification
program.S is the readable assembly. build_demo.py contains the source template and a minimal encoder. Run python build_demo.py only to regenerate both program.S and program.hex after editing the template. Changing program.S alone has no effect on the ROM. Tests expect the original program and EBREAK PC. The demo sets GPIO[7:0] to 55 hex then toggles to AA, waits for pin synchronization, starts a one-shot timer, sends OK and reads the looped-back characters. The testbench ties TX to RX and drives the high GPIO pins. Without loopback the program still finishes but receive data will depend on external input. Timer polling clears pending and the demo halts at EBREAK (cause 3, PC 0x98). The IRQ line is exposed. There is no CPU interrupt handler, CSR support or trap return. Reset restarts the CPU. Do not interpret EBREAK as a failed test.

RAM words at offsets 0, 4, 8, 12, 16 should contain 0x55, 0x123456AA, 0x4F, 0x4B and 1. The top simulation also decodes TX at bit centers and checks exact timer period. bus_tb exercises UART errors and address isolation. fault_tb injects five tiny ROM tests and checks precise fault handling.
Open gtkwave soc.vcd. Under soc_tb select clk, rst, commit, addr, data, gpio_oe, pins, tx, timer_irq, trap, cause, trap_pc, cycles and retired. Use hexadecimal buses. Zoom to 0–2 us for GPIO, 0–180 us for UART and 999–1002 us for the timer and halt.

## Timing
synthesis.log covers the generic integrated top. mapping.log and route.log cover timing_top, which retains counter activity with registered parity probes and exposes separate GPIO input, output and enable signals. The ROM is fixed. ECP5-25K CABGA381 speed 6, seed 1, 25 MHz. Read the final routed clock figure in route.log or timing.json. The reference directory contains Linux results with Yosys 0.52 and YoWASP nextpnr-ecp5 0.11.1. Placement and tool versions affect estimates. External I/O is unconstrained. Board pin mapping, external timing and physical validation remain open. Do not flash this timing wrapper.
