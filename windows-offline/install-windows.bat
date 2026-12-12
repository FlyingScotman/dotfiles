@echo off
setlocal
title Neovim Windows Offline Installer (Go / Rust / Python)

echo ============================================================
echo   Neovim Offline Installer for Windows (Go / Rust / Python)
echo ============================================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-windows.ps1"
set EXITCODE=%ERRORLEVEL%

echo.
if %EXITCODE% EQU 0 (
    echo [OK] Installation complete! Launch Neovim with: nvim
) else (
    echo [ERROR] Installer exited with code %EXITCODE%. See details above.
)
echo.
pause
exit /b %EXITCODE%
