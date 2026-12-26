# Stage 27 | Bare-metal RV32I C
Extract 17_Firmware beside 16_SoC. All RTL is local. Run from OSS CAD Suite CMD. The script assumes D:\oss-cad-suite.

* run_firmware.cmd prebuilt copies prebuilt/program.hex to program.hex and tests it. No compiler needed.
* run_firmware.cmd rebuilds from src with GNU RISC-V GCC and binutils, then tests. Install the Windows x64 ZIP from https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases so D:\riscv-gcc\bin\riscv-none-elf-gcc.exe exists. Alternatively add the extracted bin folder to PATH. The script also searches for riscv64-unknown-elf and riscv32-unknown-elf prefixes. Use modern binutils with --verilog-data-width support. The root program.hex is replaced on each run. No Python required.

The compiler builds RV32I ILP32 without compressed instructions, hardware multiply, standard libraries or an OS. startup.S establishes a 16-byte aligned stack pointer, calls main and halts via EBREAK. The linker rejects initialized globals, BSS and data constants because the Harvard data port cannot read the instruction ROM. Use immediate characters, local stack variables and volatile MMIO words. There is no printf, heap or interrupt vector. The software polls the timer flag and clears it. The bench connects TX to RX. Without loopback the example waits for incoming characters.

Instruction ROM is 1 KiB here only. Data RAM is 256 bytes at 0x000–0x0ff. The stack descends from 0x100 and must stay above 0x4b. RAM words 0x40, 0x44 and 0x48 hold error bits (zero on success), GPIO sample 0x123456aa and timer status 1. See src/soc.h for register addresses. The testbench checks UART framing and payload, timer latency, GPIO and RAM signatures, stack restoration and return value. The expected payload is fixed in tb/firmware_tb.sv. Change both program and bench when intentionally changing behavior.

Inspect build/firmware.lst for disassembly and build/firmware.map for layout after compiling. The prebuilt disassembly is under prebuilt. Open gtkwave build/firmware.vcd. Select tx, pins, timer_irq, trap, trap_pc, cycles, retired, commit, addr and data. Inspect the first 450 us for five UART frames and the last few microseconds for the timer and halt. 25 MHz is the simulated clock. Generic synthesis is not board timing verification.

Reference toolchain GCC 14.2, binutils 2.44. To reproduce on Linux from this directory use bash verify.sh with riscv64-unknown-elf tools and the HDL tools on PATH. Set CROSS to another prefix without trailing dash if needed.
