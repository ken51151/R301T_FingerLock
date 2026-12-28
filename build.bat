@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "SDCC_HOME=%CD%\Tools\SDCC"
set "SDCC_INCLUDE="
set "SDCC_LIB="
set "PATH=%SDCC_HOME%\bin;%SystemRoot%\System32"
if not exist build mkdir build
for %%F in (main func indicator power tim uart r301t) do (
    "%SDCC_HOME%\bin\sdcc.exe" -mstm8 --nostdinc -IDrivers/STM8S103/Inc -ITools/SDCC/include -Isrc -c src/%%F.c -o build/%%F.rel || exit /b 1
)
"%SDCC_HOME%\bin\sdcc.exe" -mstm8 --nostdlib -LTools/SDCC/lib/stm8 -lstm8 --out-fmt-ihx -o build/main.ihx build/main.rel build/func.rel build/indicator.rel build/power.rel build/tim.rel build/uart.rel build/r301t.rel || exit /b 1
copy /y build\main.ihx build\main.hex >nul || exit /b 1
echo Built build\main.hex
