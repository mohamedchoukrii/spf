@echo off
:: Ensure Admin Rights
net session >nul 2>&1
if %errorLevel% == 0 (
    goto :AdminConfirmed
) else (
    echo Requesting Administrator privileges...
    powershell -Command "Start-Process '%~f0' -ArgumentList '%*' -Verb RunAs"
    exit /b
)

:AdminConfirmed
cls
set "SILENT=0"
if /i "%~1"=="--silent" set "SILENT=1"
echo ===================================================
echo             DEEP SYSTEM CLEANUP
echo ===================================================
echo.
echo You will see every step below. No automatic restart will occur.
echo.

:: Visible log on Desktop
set "LOG_FILE=%USERPROFILE%\Desktop\Deep_Cleanup_Log.txt"
echo Cleanup Started: %date% %time% > "%LOG_FILE%"
echo Log will be saved to: %LOG_FILE%
echo.

:: Create temporary PowerShell script so we can show live output
set "PS_SCRIPT=%TEMP%\deep_cleanup.ps1"

(
echo $ErrorActionPreference = "Continue"
echo $logPath = "%LOG_FILE%"
echo.
echo function Write-Log {
echo     param^([string]$msg^)
echo     $timestamp = Get-Date -Format "HH:mm:ss"
echo     $line = "[$timestamp] $msg"
echo     Write-Host $line
echo     $line ^| Out-File -FilePath $logPath -Append
echo }
echo.
echo Write-Log "[*] Stopping game services and tracking telemetry..."
echo $services = @^("EasyAntiCheat", "EasyAntiCheatSys", "BEService", "vgk", "vgc", "EpicOnlineServices"^)
echo foreach ^($svc in $services^) {
echo     if ^(Get-Service -Name $svc -ErrorAction SilentlyContinue^) {
echo         Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
echo         Write-Log "  Stopped service: $svc"
echo     } else {
echo         Write-Log "  Service not found: $svc"
echo     }
echo }
echo.
echo Write-Log "[*] Terminating tracking processes..."
echo $processes = @^("EpicGamesLauncher", "Steam", "Battle.net", "FortniteClient-Win64-Shipping", "vgtray"^)
echo foreach ^($proc in $processes^) {
echo     if ^(Get-Process -Name $proc -ErrorAction SilentlyContinue^) {
echo         Stop-Process -Name $proc -Force -ErrorAction SilentlyContinue
echo         Write-Log "  Terminated process: $proc"
echo     } else {
echo         Write-Log "  Process not running: $proc"
echo     }
echo }
echo.
echo Write-Log "[*] Removing Anti-Cheat and Game Client file remnants..."
echo $paths = @^(
echo     "$env:ProgramFiles\EasyAntiCheat",
echo     "${env:ProgramFiles^(x86^)}\EasyAntiCheat",
echo     "$env:ProgramFiles\Common Files\EasyAntiCheat",
echo     "${env:ProgramFiles^(x86^)}\Common Files\EasyAntiCheat",
echo     "$env:LocalAppData\EasyAntiCheat",
echo     "$env:AppData\EasyAntiCheat",
echo     "$env:ProgramFiles\BattlEye",
echo     "${env:ProgramFiles^(x86^)}\Common Files\BattlEye",
echo     "$env:ProgramFiles\Riot Vanguard",
echo     "$env:LocalAppData\Riot Games",
echo     "$env:LocalAppData\EpicGamesLauncher",
echo     "$env:AppData\EpicGamesLauncher",
echo     "$env:LocalAppData\FortniteGame",
echo     "$env:LocalAppData\Battle.net",
echo     "$env:AppData\Battle.net",
echo     "$env:LocalAppData\Steam",
echo     "${env:ProgramFiles^(x86^)}\Steam\config"
echo ^)
echo foreach ^($path in $paths^) {
echo     if ^(Test-Path $path^) {
echo         try {
echo             Remove-Item -Path $path -Recurse -Force -ErrorAction Stop
echo             if ^(Test-Path $path^) {
echo                 Write-Log "  [FAIL] Failed to delete: $path"
echo             } else {
echo                 Write-Log "  [SUCCESS] Deleted: $path"
echo             }
echo         } catch {
echo             Write-Log "  [FAIL] Failed to delete: $path - $_"
echo         }
echo     } else {
echo         Write-Log "  Not found ^(skipped^): $path"
echo     }
echo }
echo.
echo Write-Log "[*] Purging Temporary folders and telemetry cache..."
echo $tempPaths = @^("$env:TEMP\*", "C:\Windows\Temp\*"^)
echo foreach ^($temp in $tempPaths^) {
echo     Get-ChildItem -Path $temp -Recurse -ErrorAction SilentlyContinue ^| Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
echo }
echo Write-Log "  [SUCCESS] Temp folders cleared."
echo.
echo Write-Log "[*] Cleaning tracking registry entries..."
echo $regPaths = @^(
echo     "HKLM:\SYSTEM\CurrentControlSet\Services\EasyAntiCheat",
echo     "HKLM:\SYSTEM\CurrentControlSet\Services\BEService",
echo     "HKLM:\SYSTEM\CurrentControlSet\Services\vgk",
echo     "HKLM:\SYSTEM\CurrentControlSet\Services\vgc",
echo     "HKLM:\SOFTWARE\WOW6432Node\EasyAntiCheat",
echo     "HKLM:\SOFTWARE\WOW6432Node\Valve",
echo     "HKCU:\Software\Valve",
echo     "HKLM:\SOFTWARE\Epic Games",
echo     "HKCU:\Software\Epic Games",
echo     "HKLM:\SOFTWARE\Blizzard Entertainment",
echo     "HKCU:\Software\Blizzard Entertainment"
echo ^)
echo foreach ^($reg in $regPaths^) {
echo     if ^(Test-Path $reg^) {
echo         try {
echo             Remove-Item -Path $reg -Recurse -Force -ErrorAction Stop
echo             if ^(Test-Path $reg^) {
echo                 Write-Log "  [FAIL] Failed to delete registry key: $reg"
echo             } else {
echo                 Write-Log "  [SUCCESS] Deleted registry key: $reg"
echo             }
echo         } catch {
echo             Write-Log "  [FAIL] Failed to delete registry key: $reg - $_"
echo         }
echo     } else {
echo         Write-Log "  Registry key not found ^(skipped^): $reg"
echo     }
echo }
echo.
echo Write-Log "[*] Purging browser traces ^(Epic / Fortnite / Unreal^)..."
echo $BrowserPaths = @^(
echo     "$env:LocalAppData\Google\Chrome\User Data",
echo     "$env:LocalAppData\Microsoft\Edge\User Data",
echo     "$env:AppData\Mozilla\Firefox\Profiles"
echo ^)
echo foreach ^($BPath in $BrowserPaths^) {
echo     if ^(Test-Path $BPath^) {
echo         Get-ChildItem -Path $BPath -Recurse -Include *cache*,*cookie*,*local storage* -ErrorAction SilentlyContinue ^| ForEach-Object {
echo             if ^($_.Name -match "epicgames|fortnite|unrealengine"^) {
echo                 try {
echo                     Remove-Item $_.FullName -Force -Recurse -ErrorAction Stop
echo                     Write-Log "  [SUCCESS] Browser trace wiped: $($_.FullName)"
echo                 } catch {
echo                     Write-Log "  [FAIL] Browser trace locked: $($_.FullName)"
echo                 }
echo             }
echo         }
echo     }
echo }
echo Write-Log "  Browser trace purge complete."
echo.
echo Write-Log "[*] Randomizing MachineGuid..."
echo try {
echo     $NewGuid = [Guid]::NewGuid^(^).ToString^(^)
echo     Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Cryptography" -Name "MachineGuid" -Value $NewGuid -ErrorAction Stop
echo     Write-Log "  [SUCCESS] MachineGuid randomized to: $NewGuid"
echo } catch {
echo     Write-Log "  [FAIL] Could not randomize MachineGuid: $_"
echo }
echo.
echo Write-Log "[*] Clearing Windows Jump Lists and Recent files..."
echo $ShellPaths = @^(
echo     "$env:AppData\Microsoft\Windows\Recent\AutomaticDestinations",
echo     "$env:AppData\Microsoft\Windows\Recent\CustomDestinations",
echo     "$env:AppData\Microsoft\Windows\Recent"
echo ^)
echo foreach ^($SPath in $ShellPaths^) {
echo     if ^(Test-Path $SPath^) {
echo         Remove-Item -Path "$SPath\*" -Force -ErrorAction SilentlyContinue
echo         Write-Log "  Cleared: $SPath"
echo     }
echo }
echo Write-Log "  Jump lists / recent items cleared."
echo.
echo Write-Log "[*] Flushing DNS and resetting network stack..."
echo Clear-DnsClientCache -ErrorAction SilentlyContinue
echo ipconfig /flushdns ^| Out-Null
echo netsh int ip reset ^| Out-Null
echo Write-Log "  [SUCCESS] DNS flushed + netsh int ip reset completed."
echo.
echo Write-Log ""
echo Write-Log "==================================================="
echo Write-Log " CLEANUP FINISHED"
echo Write-Log " Log saved to: $logPath"
echo Write-Log "==================================================="
echo Write-Host ""
if "%SILENT%"=="1" (
    echo Write-Host ""
) else (
    echo Write-Host "Press any key to close this window..." -ForegroundColor Cyan
    echo $null = $Host.UI.RawUI.ReadKey^("NoEcho,IncludeKeyDown"^)
)
) > "%PS_SCRIPT%"

:: Run the PowerShell script visibly (no -WindowStyle Hidden)
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%"

:: Clean up temp script
if exist "%PS_SCRIPT%" del /f /q "%PS_SCRIPT%"

echo.
echo Done. No restart was performed.
echo Log file is on your Desktop: Deep_Cleanup_Log.txt
if "%SILENT%"=="0" pause
exit /b 0
