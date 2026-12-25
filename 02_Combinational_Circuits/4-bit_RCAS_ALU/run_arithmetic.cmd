@echo off
setlocal

call D:\oss-cad-suite\environment.bat

echo ========================================
echo 4-BIT ARITHMETIC CIRCUIT VERIFICATION
echo ========================================

for %%N in (rca4 addsub4 alu4) do (

    echo.
    echo Testing %%N...

    pushd "%~dp0%%N" || exit /b 1

    iverilog -g2012 -Wall -s %%N_tb -o simulation.vvp %%N.v %%N_tb.v

    if errorlevel 1 (
        echo COMPILATION FAILED
        popd
        exit /b 1
    )

    vvp simulation.vvp

    if errorlevel 1 (
        echo SIMULATION FAILED
        popd
        exit /b 1
    )

    popd
)

echo.
echo ========================================
echo ALL THREE SIMULATIONS PASSED
echo ========================================

endlocal
