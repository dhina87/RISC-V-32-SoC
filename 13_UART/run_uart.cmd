@echo off
setlocal
where iverilog.exe >nul 2>&1 || call "D:\oss-cad-suite\environment.bat"
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
pushd "%~dp0" || exit /b 1
iverilog -g2012 -Wall -s rx_tb -o rx.vvp -f rtl.f tb/rx_tb.sv || goto fail
vvp rx.vvp +wave || goto fail
iverilog -g2012 -Wall -s loop_tb -o loop.vvp -f rtl.f tb/loop_tb.sv || goto fail
vvp loop.vvp +wave || goto fail
verilator_bin.exe --lint-only -Wall --top-module uart -f rtl.f || goto fail
yosys -s synth.ys > synthesis.log || goto fail
echo PASS UART simulation, lint and synthesis
popd
exit /b 0
:fail
echo UART failed. Check the first error and close any open VCD files before retrying.
popd
exit /b 1
