@echo off
setlocal
chcp 65001 >nul
title VocaLens - Run project
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\run-project.ps1" %*
if errorlevel 1 (
    echo.
    echo VocaLens could not start. Read the error above.
    pause
    exit /b 1
)
endlocal
