@echo off
setlocal
where iverilog.exe >nul 2>&1 || call "D:\oss-cad-suite\environment.bat"
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
pushd "%~dp0" || exit /b 1
iverilog -g2012 -Wall -s bus_tb -o bus.vvp rtl/gpio32.sv rtl/gpio_pads.sv tb/bus_tb.sv || goto fail
vvp bus.vvp +wave || goto fail
iverilog -g2012 -Wall -s pads_tb -o pads.vvp rtl/gpio32.sv rtl/gpio_pads.sv tb/pads_tb.sv || goto fail
vvp pads.vvp +wave || goto fail
verilator_bin.exe --lint-only -Wall --top-module gpio32 rtl/gpio32.sv || goto fail
verilator_bin.exe --lint-only -Wall --top-module gpio_pads rtl/gpio_pads.sv || goto fail
yosys -s synth.ys > synthesis.log || goto fail
echo PASS GPIO simulation, lint and controller synthesis
popd
exit /b 0
:fail
echo GPIO failed. Check the first error and synthesis.log if synthesis started.
popd
exit /b 1
