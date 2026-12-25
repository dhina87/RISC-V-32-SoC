@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
if not exist program.hex goto fail
set "MODE="
if /I "%~1"=="demo" set "MODE=+demo"
iverilog -g2012 -Wall -s rv32i_tb -o cpu.vvp -f rtl.f tb/rv32i_tb.sv || goto fail
vvp cpu.vvp %MODE% || goto fail
verilator_bin.exe --lint-only -Wall --top-module rv32i_top -f rtl.f || goto fail
yosys -s synth.ys > synthesis.log || goto fail
echo PASS CPU simulation, lint and synthesis. See cpu.vcd and synthesis.log
popd
exit /b 0
:fail
echo CPU run failed. Check program.hex, terminal output and synthesis.log if synthesis started.
popd
exit /b 1
