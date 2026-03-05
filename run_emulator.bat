@echo off
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0scripts\run_android_emulator.ps1"
endlocal
