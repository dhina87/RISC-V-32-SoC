@echo off
setlocal

if not exist "D:\oss-cad-suite\bin\iverilog.exe" goto fail

call "D:\oss-cad-suite\environment.bat"

set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
set "P=D:\riscv-gcc\bin\riscv-none-elf"

pushd "%~dp0" || exit /b 1

if not exist build mkdir build

if /i "%~1"=="prebuilt" goto prebuilt

echo.
echo [1/6] Compiling C firmware...

"%P%-gcc.exe" -march=rv32i -mabi=ilp32 -Os -ffreestanding --param=min-pagesize=0 -fno-builtin -fno-pic -fno-pie -msmall-data-limit=0 -mno-relax -nostdlib -Wall -Wextra -Wl,-T,src/link.ld,-Map,build/firmware.map src/startup.S src/main.c -o build/firmware.elf
if errorlevel 1 goto fail

echo [2/6] Generating firmware files...

"%P%-objcopy.exe" -O binary -j .text build/firmware.elf build/firmware.bin
if errorlevel 1 goto fail

"%P%-objdump.exe" -d build/firmware.elf > build/firmware.lst
if errorlevel 1 goto fail

"%P%-size.exe" build/firmware.elf
if errorlevel 1 goto fail

"%P%-objcopy.exe" -O verilog --verilog-data-width=4 -j .text --pad-to=0x400 --gap-fill=0 build/firmware.elf program.hex
if errorlevel 1 goto fail

echo PASS firmware compilation
goto simulate

:prebuilt
echo Using prebuilt firmware...
copy /y prebuilt\program.hex program.hex >nul
if errorlevel 1 goto fail

:simulate
echo.
echo [3/6] Compiling SystemVerilog...

iverilog -g2012 -Wall -s firmware_tb -o build\fw.vvp -f rtl.f rtl\gpio_pads.sv tb\firmware_tb.sv
if errorlevel 1 goto fail

echo [4/6] Running firmware simulation...

vvp build\fw.vvp +wave
if errorlevel 1 goto fail

echo [5/6] Running Verilator lint...

verilator_bin.exe --lint-only -Wall --top-module rv32i_soc -f rtl.f
if errorlevel 1 goto fail

echo [6/6] Running Yosys synthesis...

yosys -s synth.ys > build\synthesis.log
if errorlevel 1 goto fail

echo.
echo ============================================
echo PASS Stage 27 simulation, lint and synthesis
echo ============================================

popd
exit /b 0

:fail
echo.
echo ============================================
echo FAILED Stage 27 - Check the preceding step
echo ============================================
popd
exit /b 1