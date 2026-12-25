@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
set "RTL=alu_decoder.sv main_decoder.sv imm_gen.sv branch_unit.sv"
for %%N in (imm_gen alu_decoder branch_unit main_decoder) do (
    iverilog -g2012 -Wall -s %%N_tb -o %%N.vvp %RTL% %%N_tb.sv || goto fail
    vvp %%N.vvp || goto fail
)
for %%N in (imm_gen alu_decoder branch_unit main_decoder) do (
    verilator_bin.exe --lint-only -Wall --top-module %%N %RTL% || goto fail
    yosys -p "read_verilog -sv %RTL%; synth -top %%N; check -assert; stat" > %%N.log || goto fail
)
echo PASS simulation, lint and synthesis
popd
exit /b 0
:fail
echo Check the first error and any generated synthesis logs.
popd
exit /b 1
