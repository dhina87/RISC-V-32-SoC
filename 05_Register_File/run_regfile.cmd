@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
iverilog -g2012 -Wall -s regfile32_tb -o simulation.vvp regfile32.sv regfile32_tb.sv || goto fail
vvp simulation.vvp || goto fail
verilator_bin.exe --lint-only -Wall regfile32.sv || goto fail
yosys -p "read_verilog -sv regfile32.sv; synth -top regfile32; check -assert; stat" > synthesis.log || goto fail
echo PASS simulation, lint and synthesis
popd
exit /b 0
:fail
echo Failed. Check terminal messages and synthesis.log if synthesis started.
popd
exit /b 1
