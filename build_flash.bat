@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
if not "%~2"=="" goto usage
if not "%~1"=="" if /i not "%~1"=="--dry-run" goto usage

call build.bat
if errorlevel 1 exit /b 1
call .\flash.bat "%~1"
exit /b %ERRORLEVEL%

:usage
echo Usage: build_flash.bat [--dry-run] 1>&2
exit /b 2
