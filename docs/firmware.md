# Bare-metal C firmware

![Firmware compilation and execution flow](images/firmware_flow.png)

[Startup](../17_Firmware/src/startup.S) sets sp to 0x100, calls main and executes EBREAK after return. The stack grows downward in the 256-byte data RAM. Keep it above 0x4B to protect the result words.

[main.c](../17_Firmware/src/main.c) configures GPIO, starts a timer, exchanges five characters and acknowledges the timer by polling. [soc.h](../17_Firmware/src/soc.h) defines the volatile registers. TX must be connected to RX for this program to complete. The simulation supplies the loopback and drives GPIO bits 31–8.

| RAM address | Expected word | Check |
|---|---|---|
| 0x40 | 0 | No byte mismatch or UART error |
| 0x44 | 0x123456AA | Input pattern plus driven low byte |
| 0x48 | 1 | Timer pending observed |

The [linker script](../17_Firmware/src/link.ld) accepts up to 1024 bytes of instructions. The verified build used 304 bytes. The data port cannot fetch constants stored in instruction ROM. The example therefore uses immediate characters and stack locals. Global data initialization, a C library and trap return are not supplied.

The [prebuilt disassembly](../17_Firmware/prebuilt/firmware.lst) shows the RV32I ILP32 machine instructions. Compare against your own build if compiler versions differ. See [running the demos](getting_started.md).
