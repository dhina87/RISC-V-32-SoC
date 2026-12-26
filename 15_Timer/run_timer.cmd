@echo off
setlocal
where iverilog.exe >nul 2>&1 || call "D:\oss-cad-suite\environment.bat"
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
pushd "%~dp0" || exit /b 1
iverilog -g2012 -Wall -s bus_tb -o bus.vvp rtl/timer32.sv tb/bus_tb.sv || goto fail
vvp bus.vvp +wave || goto fail
iverilog -g2012 -Wall -s timing_tb -o timing.vvp rtl/timer32.sv tb/timing_tb.sv || goto fail
vvp timing.vvp +wave || goto fail
verilator_bin.exe --lint-only -Wall --top-module timer32 rtl/timer32.sv || goto fail
yosys -s synth.ys > synthesis.log || goto fail
echo PASS Timer simulation, lint and controller synthesis
popd
exit /b 0
:fail
echo Timer failed. Check the first error and synthesis.log if synthesis started.
popd
exit /b 1
