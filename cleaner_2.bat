@echo off
setlocal EnableDelayedExpansion
title Deep OS Trace & Cache Cleaner

:: Check for Administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Please right-click this file and select "Run as administrator".
    pause
    exit /b
)

:: Auto-mode: if /auto passed, skip confirmation
set "AUTO=0"
for %%A in (%*) do (
    if /i "%%~A"=="/auto" set "AUTO=1"
)

if "%AUTO%"=="1" goto :StartClean

echo ========================================================
echo   DEEP OS TRACE, FIREWALL ^& SHADER CACHE CLEANER
echo   WARNING: This clears GPU shader caches, Windows
echo   execution logs, Recent files, and game Firewall rules.
echo ========================================================
echo.
choice /c YN /m "Are you sure you want to proceed"
if errorlevel 2 exit /b

:StartClean
echo.
echo [1/6] Removing Windows Firewall rules for Steam, Rob Run, and EOS...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetFirewallRule | Where-Object { $_.DisplayName -match 'Steam|Rob Run|RobRun|Kefir|Epic Online Services' -or $_.ApplicationName -match 'steam|robrun|rob run|kefir|epiconlineservices' } | Remove-NetFirewallRule -ErrorAction SilentlyContinue"

echo [2/6] Removing Epic Online Services system files...
sc stop "EpicOnlineServices" >nul 2>&1
sc delete "EpicOnlineServices" >nul 2>&1
if exist "C:\Program Files (x86)\Epic Games\Epic Online Services" (
    rmdir /s /q "C:\Program Files (x86)\Epic Games\Epic Online Services" >nul 2>&1
    echo   Removed: C:\Program Files (x86)\Epic Games\Epic Online Services
)

echo [3/6] Clearing GPU Shader Caches (NVIDIA, AMD, DirectX)...
del /f /s /q "%LOCALAPPDATA%\NVIDIA\DXCache\*.*" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\NVIDIA\GLCache\*.*" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\NVIDIA Corporation\NV_Cache\*.*" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\AMD\DxCache\*.*" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\AMD\GLCache\*.*" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\D3DSCache\*.*" >nul 2>&1

echo [4/6] Clearing Windows Error Reporting & Crash Dumps...
del /f /s /q "%LOCALAPPDATA%\CrashDumps\*.*" >nul 2>&1
del /f /s /q "C:\ProgramData\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
del /f /s /q "C:\ProgramData\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1

echo [5/6] Clearing Windows Execution History (UserAssist, BAM, Recent)...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist" /f >nul 2>&1
reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache" /f >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings\*' -ErrorAction SilentlyContinue | ForEach-Object { Get-ItemProperty $_.PSPath | Get-Member -MemberType NoteProperty | Where-Object { $_.Name -match 'steam|robrun|rob run|kefir' } | ForEach-Object { Remove-ItemProperty -Path $_.PSPath -Name $_.Name -ErrorAction SilentlyContinue } }"
del /f /q "%APPDATA%\Microsoft\Windows\Recent\*.lnk" >nul 2>&1
del /f /q "%APPDATA%\Microsoft\Windows\Recent\AutomaticDestinations\*.*" >nul 2>&1
del /f /q "%APPDATA%\Microsoft\Windows\Recent\CustomDestinations\*.*" >nul 2>&1

echo [6/6] Flushing DNS and Temporary System Files...
ipconfig /flushdns >nul 2>&1
del /f /s /q "%TEMP%\*.*" >nul 2>&1

echo.
echo ========================================================
echo   DEEP CLEAN COMPLETE. Restart your PC to finalize.
echo ========================================================
if "%AUTO%"=="0" pause
exit /b
