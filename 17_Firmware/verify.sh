set -e
mkdir -p build
p=${CROSS:-riscv64-unknown-elf}
$p-gcc -march=rv32i -mabi=ilp32 -Os -ffreestanding --param=min-pagesize=0 -fno-builtin -fno-pic -fno-pie -msmall-data-limit=0 -mno-relax -nostdlib -Wall -Wextra -Wl,-T,src/link.ld,-Map,build/firmware.map src/startup.S src/main.c -o build/firmware.elf
$p-objcopy -O binary -j .text build/firmware.elf build/firmware.bin
$p-objdump -d build/firmware.elf >build/firmware.lst
$p-size build/firmware.elf
$p-objcopy -O verilog --verilog-data-width=4 -j .text --pad-to=0x400 --gap-fill=0 build/firmware.elf program.hex
iverilog -g2012 -Wall -s firmware_tb -o build/fw.vvp -f rtl.f rtl/gpio_pads.sv tb/firmware_tb.sv
vvp build/fw.vvp +wave
verilator --lint-only -Wall --top-module rv32i_soc -f rtl.f
yosys -s synth.ys >build/synthesis.log
