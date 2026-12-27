@echo off
chcp 65001 >nul
title بناء وتوقيع USB_NTFS_Shield.exe
cd /d "%~dp0"

if not exist "%~dp0Build_Shield.ps1" (
    echo [خطأ] لم يتم العثور على ملف Build_Shield.ps1 في هذا المجلد.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Build_Shield.ps1"

echo.
pause