@echo off
setlocal
cd /d "%~dp0" || exit /b 1
where yosys.exe >nul 2>&1 || call "D:\oss-cad-suite\environment.bat"
where yosys.exe >nul 2>&1 || (echo Missing yosys.exe & exit /b 1)
where nextpnr-ecp5.exe >nul 2>&1 || (echo Missing nextpnr-ecp5.exe in PATH & exit /b 1)
cd /d "%~dp0"
if not exist "..\11_Benchmarks\rtl\rv32i_pipe.sv" (echo Extract 12_Timing beside 11_Benchmarks & exit /b 1)
if not exist build\rtl mkdir build\rtl
copy /y "..\11_Benchmarks\rtl\*.sv" build\rtl\ >nul || exit /b 1
copy /y "..\11_Benchmarks\program.hex" build\ >nul || exit /b 1
copy /y timing_top.sv build\ >nul || exit /b 1
copy /y timing.ys build\ >nul || exit /b 1
pushd build || exit /b 1
if exist summary.txt del summary.txt
echo Mapping RV32I to ECP5...
yosys -s timing.ys >synth.log 2>&1 || goto fail
echo Placing and routing at 25 MHz...
nextpnr-ecp5 --25k --package CABGA381 --speed 6 --freq 25 --seed 1 --lpf-allow-unconstrained --timing-allow-fail --json cpu.json --report timing.json >route.log 2>&1 || goto fail
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $j=Get-Content -Raw timing.json | ConvertFrom-Json; $v=@($j.fmax.PSObject.Properties | ForEach-Object { $_.Value }); if($v.Count -ne 1 -or $v[0].achieved -le 0){throw 'Expected one clock'}; $m=$v[0].achieved; $t=$v[0].constraint; $p=1000/$m; $s=1000/$t-$p; $status=if($s -ge 0){'MET'}else{'MISSED'}; ('Target {0:F2} MHz | Fmax {1:F2} MHz | Minimum period {2:F3} ns | Estimated setup margin {3:F3} ns | {4}' -f $t,$m,$p,$s,$status) | Tee-Object summary.txt" || goto fail
findstr /i /c:"Critical path report" /c:"ns logic" route.log
popd
exit /b 0
:fail
echo Timing run failed. Inspect build\synth.log and build\route.log
popd
exit /b 1
