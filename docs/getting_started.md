# Build and run on Windows

Use the OSS CAD Suite Command Prompt or a VS Code CMD terminal with the suite initialized. These scripts assume the suite is installed at D:\oss-cad-suite. Adapt hard-coded paths in your local runner if needed. Start each example at the repository root.

## C demo from the prebuilt image

```bat
cd 17_Firmware
run_firmware.cmd prebuilt
gtkwave build\firmware.vcd
```

The prebuilt image ignores edits to C sources. Look for RV32I followed by the UART, GPIO, timer, stack and EBREAK pass message. In GTKWave inspect tx, pins, timer_irq and trap. The bench ties TX to RX.

## Recompile the C demo

Install a bare-metal GNU RISC-V toolchain with GCC, objcopy, objdump and size. The verified Windows setup uses the following executable path.

```bat
D:\riscv-gcc\bin\riscv-none-elf-gcc.exe --version
cd 17_Firmware
run_firmware.cmd
```

Inspect build/firmware.lst to trace calls and build/synthesis.log for the structural check. Use the Windows script from this directory even if your shell also contains a host C compiler.

## Assembly integration and FPGA timing

```bat
cd 16_SoC
run_soc.cmd
gtkwave soc.vcd
```

This requires nextpnr-ecp5 in addition to Icarus, VVP, Verilator and Yosys. Read the final clock estimate in route.log. The waveform should end with EBREAK at 0x98. Close open waveforms before rerunning if Windows locks a file.

## Common issues

Keep each runner beside its own rtl and tb folders. Loading every stage together produces duplicate module definitions. The timing-only runner in 12_Timing reads the sibling 11_Benchmarks folder. If the compiler is missing, use prebuilt mode. For elaboration errors check that the compilation command includes the testbench file on the same command line.
