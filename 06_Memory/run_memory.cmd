@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
if not exist program.hex goto fail
for %%N in (imem dmem) do (
    iverilog -g2012 -Wall -s %%N_tb -o %%N.vvp %%N.sv %%N_tb.sv || goto fail
    vvp %%N.vvp || goto fail
)
for %%N in (imem dmem) do (
    verilator_bin.exe --lint-only -Wall %%N.sv || goto fail
    yosys -p "read_verilog -sv %%N.sv; synth -top %%N; check -assert; stat" > %%N.log || goto fail
)
echo PASS simulation, lint and synthesis
popd
exit /b 0
:fail
echo Check program.hex, the terminal messages and any synthesis logs.
popd
exit /b 1
