@echo off
title Instalador Automatico - SM64 Coop Deluxe
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar.ps1"
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Hubo un problema durante la instalacion. Revisa el mensaje anterior.
    pause
)
