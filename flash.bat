@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
if not "%~2"=="" goto usage
if not "%~1"=="" if /i not "%~1"=="--dry-run" goto usage

if not exist build\main.hex (
    echo Missing build\main.hex. Run build.bat first. 1>&2
    exit /b 1
)
for %%F in (build\main.hex) do if %%~zF==0 exit /b 1
set "HEX=%CD%\build\main.hex"
set "STVP=%ProgramFiles(x86)%\STMicroelectronics\st_toolset\stvp\STVP_CmdLine.exe"
if defined STVP_CMD set "STVP=%STVP_CMD%"
if not exist "%STVP%" (
    echo STVP_CmdLine.exe not found. Set STVP_CMD to its full path. 1>&2
    exit /b 2
)

set "FLAGS=-BoardName=ST-LINK -Port=USB -ProgMode=SWIM -Device=STM8S103F2 -verif -no_loop -no_log"
if /i "%~1"=="--dry-run" (
    echo Dry run only: "%STVP%" %FLAGS% -FileProg="%HEX%"
    exit /b 0
)

for %%I in ("%STVP%") do pushd "%%~dpI" || exit /b 2
"%STVP%" %FLAGS% -FileProg="%HEX%"
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" echo STVP failed with exit code %RC%. 1>&2
exit /b %RC%

:usage
echo Usage: flash.bat [--dry-run] 1>&2
exit /b 2
