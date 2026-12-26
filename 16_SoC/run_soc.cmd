@echo off
setlocal
where iverilog.exe >nul 2>&1 || call "D:\oss-cad-suite\environment.bat"
set "VERILATOR_ROOT=D:\oss-cad-suite\share\verilator"
pushd "%~dp0" || exit /b 1
for %%T in (bus fault soc) do (
  iverilog -g2012 -Wall -s %%T_tb -o %%T.vvp -f rtl.f rtl/gpio_pads.sv tb/%%T_tb.sv || goto fail
  vvp %%T.vvp +wave || goto fail
)
verilator_bin.exe --lint-only -Wall --top-module rv32i_soc -f rtl.f || goto fail
verilator_bin.exe --lint-only -Wall --top-module gpio_pads rtl/gpio_pads.sv || goto fail
yosys -s synth.ys >synthesis.log || goto fail
echo PASS SoC simulation, lint and synthesis
echo Mapping and routing ECP5 at 25 MHz...
yosys -s timing.ys >mapping.log || goto fail
nextpnr-ecp5 --25k --package CABGA381 --speed 6 --freq 25 --seed 1 --lpf-allow-unconstrained --json soc.json --report timing.json >route.log 2>&1 || goto fail
findstr /i /c:"Max frequency" /c:"Program finished" route.log
echo PASS Stage 26 including internal timing at 25 MHz
popd
exit /b 0
:fail
echo Stage 26 stopped. Inspect the first error and the log for the failed stage.
popd
exit /b 1
