@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "SDCC_HOME=%CD%\Tools\SDCC"
set "SDCC_INCLUDE="
set "SDCC_LIB="
set "PATH=%SDCC_HOME%\bin;%SystemRoot%\System32"
if not exist build mkdir build
"%SDCC_HOME%\bin\sdcc.exe" -mstm8 --nostdinc --nostdlib -IDrivers/STM8S103/Inc -ITools/SDCC/include -LTools/SDCC/lib/stm8 -lstm8 --out-fmt-ihx -o build/main.ihx main.c || exit /b 1
copy /y build\main.ihx build\main.hex >nul || exit /b 1
echo Built build\main.hex
