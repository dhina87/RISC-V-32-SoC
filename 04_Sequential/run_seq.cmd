@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
iverilog -g2012 -Wall -s sequential_tb -o simulation.vvp dff.sv reg32.sv counter4.sv pc32.sv sequential_tb.sv || goto fail
vvp simulation.vvp || goto fail
for %%N in (dff reg32 counter4 pc32) do (
    verilator_bin.exe --lint-only -Wall %%N.sv || goto fail
    yosys -p "read_verilog -sv %%N.sv; synth -top %%N; check -assert; stat" > %%N.log || goto fail
)
echo PASS simulation, lint and synthesis
popd
exit /b 0
:fail
echo Check terminal messages and any synthesis logs.
popd
exit /b 1
