@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
iverilog -g2012 -Wall -s alu32_tb -o simulation.vvp alu32.sv alu32_tb.sv || goto failed
vvp simulation.vvp || goto failed
verilator_bin.exe --lint-only -Wall alu32.sv || goto failed
yosys -p "read_verilog -sv alu32.sv; synth -top alu32; check -assert; stat" > synthesis.log
if errorlevel 1 goto failed
echo PASS simulation, lint and synthesis. See synthesis.log and wave.vcd.
popd
exit /b 0
:failed
echo Check the messages above and synthesis.log if synthesis started.
popd
exit /b 1
