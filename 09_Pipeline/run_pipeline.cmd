@echo off
setlocal
call D:\oss-cad-suite\environment.bat
pushd "%~dp0" || exit /b 1
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
if not exist program.hex goto fail
set "MODE="
if /I "%~1"=="demo" set "MODE=+demo"
if /I "%~1"=="hazards" set "MODE=+hazards"
if not defined MODE (
    iverilog -g2012 -Wall -s hazard_tb -o hazard.vvp rtl/hazard_unit.sv tb/hazard_tb.sv || goto fail
    vvp hazard.vvp || goto fail
)
iverilog -g2012 -Wall -s pipeline_tb -o pipe.vvp -f rtl.f reference/rv32i_core.sv reference/rv32i_top.sv tb/pipeline_tb.sv || goto fail
vvp pipe.vvp %MODE% || goto fail
if defined MODE goto done
verilator_bin.exe --lint-only -Wall --top-module rv32i_pipe -f rtl.f || goto fail
yosys -s synth.ys > synthesis.log || goto fail
echo PASS pipeline regression, lint and synthesis
:done
echo Open gtkwave pipeline.vcd
popd
exit /b 0
:fail
echo Failed. Check the first error and synthesis.log if synthesis started.
popd
exit /b 1
