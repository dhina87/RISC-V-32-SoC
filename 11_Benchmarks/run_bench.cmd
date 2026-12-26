@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
iverilog -g2012 -Wall -s bench_tb -o bench.vvp -f rtl.f reference/rv32i_core.sv reference/rv32i_top.sv tb/bench_tb.sv || goto fail
vvp bench.vvp +wave || goto fail
verilator_bin.exe --lint-only -Wall --top-module rv32i_pipe -f rtl.f || goto fail
yosys -s synth.ys > synthesis.log || goto fail
echo PASS seven benchmarks. See benchmarks.csv and bench.vcd
popd
exit /b 0
:fail
echo Check the first error. Close benchmarks.csv or bench.vcd before retrying.
popd
exit /b 1
