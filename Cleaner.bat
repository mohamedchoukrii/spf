@echo off
title Cleaner - Full Game, Steam & System Trace Utility
color 0B
setlocal EnableExtensions EnableDelayedExpansion

:: ============================================================================
::  1. Administrator Privilege Check (UAC Elevation)
:: ============================================================================
fltmc >nul 2>&1
if %errorlevel% equ 0 goto :AdminReady

echo.
echo  [!] Administrator privileges are required. Requesting elevation...
powershell -NoProfile -Command "Start-Process cmd.exe -ArgumentList '/c \"%~f0\" %*' -Verb RunAs" >nul 2>&1
if errorlevel 1 (
    echo  [X] Elevation failed. Please right-click cleaner.bat and select "Run as administrator".
    echo.
    pause
    exit /b 1
)
exit /b 0

:AdminReady
cls

:: Auto-mode: if /deep passed, skip menu
set "DEEP=0"
set "MODE_LABEL=NORMAL CLEAN"
set "AUTO=0"
for %%A in (%*) do (
    if /i "%%~A"=="/deep" (
        set "DEEP=1"
        set "MODE_LABEL=DEEP CLEAN"
        set "AUTO=1"
    )
    if /i "%%~A"=="/normal" (
        set "DEEP=0"
        set "MODE_LABEL=NORMAL CLEAN"
        set "AUTO=1"
    )
)

if "%AUTO%"=="1" goto :StartClean

echo.
echo  ====================================================================
echo                     CLEANER - FULL TRACE & CACHE UTILITY
echo  ====================================================================
echo.
echo    [1] Normal Clean   - Processes, caches, temp, Rob Run, Epic, Steam user/app traces
echo    [2] Deep Clean     - Full wipe: Steam (all drives/files/services), Rob Run, Epic,
echo                         Anti-Cheats, Browsers, Firewall, Scheduled Tasks, Logs, DNS
echo.
set "MODE_CHOICE="
set /p "MODE_CHOICE=  Select mode (1/2): "

if "%MODE_CHOICE%"=="2" (
    set "DEEP=1"
    set "MODE_LABEL=DEEP CLEAN"
) else (
    set "DEEP=0"
    set "MODE_LABEL=NORMAL CLEAN"
)

:StartClean
echo.
echo  [*] Starting %MODE_LABEL%...
echo.

:: ============================================================================
::  2. Terminate All Game, Steam, Rob Run, Epic & Anti-Cheat Processes
:: ============================================================================
echo  ^> [Step 1/9] Terminating running game, Steam, Rob Run, and anti-cheat processes...
for %%P in (
    "Steam.exe"
    "steamwebhelper.exe"
    "SteamService.exe"
    "steamerrorreporter.exe"
    "steamerrorreporter64.exe"
    "GameOverlayUI.exe"
    "streaming_client.exe"
    "WriteMiniDump.exe"
    "gldriverquery.exe"
    "gldriverquery64.exe"
    "vulkandriverquery.exe"
    "vulkandriverquery64.exe"
    "ROB RUN.exe"
    "RobRun.exe"
    "Rob_Run.exe"
    "UnityCrashHandler64.exe"
    "UnityCrashHandler32.exe"
    "EpicGamesLauncher.exe"
    "EpicWebHelper.exe"
    "EpicOnlineServicesUserHelper.exe"
    "FortniteLauncher.exe"
    "FortniteClient-Win64-Shipping.exe"
    "FortniteClient-Win64-Shipping_EAC.exe"
    "FortniteClient-Win64-Shipping_BE.exe"
    "FortniteClient-Win64-Shipping_EAC_EOS.exe"
    "UnrealCEFSubProcess.exe"
    "CEFProcess.exe"
    "EasyAntiCheat.exe"
    "EasyAntiCheat_EOS.exe"
    "EasyAntiCheat_Setup.exe"
    "BEService.exe"
    "BEService_x64.exe"
    "BEServices.exe"
    "BattleEye.exe"
    "RobloxPlayerBeta.exe"
    "RobloxPlayerLauncher.exe"
    "NVDisplay.Container.exe"
    "nvcontainer.exe"
    "nvsphelper64.exe"
) do (
    taskkill /f /im "%%~P" >nul 2>&1
)

if "%DEEP%"=="1" (
    for %%P in (
        "vgtray.exe"
        "RiotClientServices.exe"
        "Agent.exe"
        "Battle.net.exe"
        "RobloxStudioBeta.exe"
        "RobloxCrashHandler.exe"
        "NVIDIA Share.exe"
        "NVIDIA Web Helper.exe"
        "GameBar.exe"
        "GameBarFTServer.exe"
        "XboxPcApp.exe"
    ) do (
        taskkill /f /im "%%~P" >nul 2>&1
    )
)

:: ============================================================================
::  3. Stop & Remove Game / Steam / Anti-Cheat Services
:: ============================================================================
echo  ^> [Step 2/9] Stopping and removing game, Steam, and anti-cheat services...
sc stop "Steam Client Service" >nul 2>&1
if "%DEEP%"=="1" (
    sc delete "Steam Client Service" >nul 2>&1
    for %%S in (
        EasyAntiCheat
        EasyAntiCheatSys
        EasyAntiCheat_EOS
        BEService
        BEDaisy
        vgk
        vgc
        EpicOnlineServices
        FortniteClient-Win64-Shipping_EAC_EOS
        FortniteClient-Win64-Shipping_EAC
        FortniteClient-Win64-Shipping_BE
    ) do (
        sc stop "%%S" >nul 2>&1
        sc delete "%%S" >nul 2>&1
    )

    :: Discover and remove any dynamic Epic / EasyAntiCheat / Steam services
    for /f "usebackq delims=" %%L in (`wmic service where "name like '%%EpicOnline%%' or name like '%%EpicGames%%' or name like '%%EasyAntiCheat%%' or name like '%%Steam Client%%'" get Name /value 2^>nul`) do (
        for /f "tokens=1,* delims==" %%A in ("%%L") do (
            if /i "%%A"=="Name" (
                sc stop "%%B" >nul 2>&1
                sc delete "%%B" >nul 2>&1
            )
        )
    )
)

:: ============================================================================
::  4. FULL Rob Run Removal (All Drives, Steam Libraries, AppData, Registry)
:: ============================================================================
echo  ^> [Step 3/9] Removing ALL Rob Run files, saves, configs, and registry traces...

for %%D in (
    "%USERPROFILE%\AppData\LocalLow\Kefir"
    "%USERPROFILE%\AppData\LocalLow\Kefir\ROB RUN"
    "%USERPROFILE%\AppData\LocalLow\Unity\Kefir_ROB RUN"
    "%USERPROFILE%\AppData\LocalLow\Unity\ROB RUN"
    "%LOCALAPPDATA%\ROB RUN"
    "%LOCALAPPDATA%\RobRun"
    "%LOCALAPPDATA%\Kefir"
    "%APPDATA%\ROB RUN"
    "%APPDATA%\RobRun"
    "%APPDATA%\Kefir"
    "%USERPROFILE%\Documents\ROB RUN"
    "%USERPROFILE%\Documents\Kefir"
    "%USERPROFILE%\Saved Games\ROB RUN"
    "%USERPROFILE%\Saved Games\Kefir"
    "%TEMP%\Kefir"
    "%TEMP%\ROB RUN"
    "%TEMP%\RobRun"
) do (
    if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
)

for /d %%D in (
    "%LOCALAPPDATA%\*ROB*RUN*"
    "%LOCALAPPDATA%\*RobRun*"
    "%LOCALAPPDATA%\*Kefir*"
    "%USERPROFILE%\AppData\LocalLow\*ROB*RUN*"
    "%USERPROFILE%\AppData\LocalLow\*RobRun*"
    "%USERPROFILE%\AppData\LocalLow\*Kefir*"
    "%USERPROFILE%\AppData\LocalLow\Unity\*ROB*RUN*"
    "%USERPROFILE%\AppData\LocalLow\Unity\*RobRun*"
    "%USERPROFILE%\AppData\LocalLow\Unity\*Kefir*"
    "%APPDATA%\*ROB*RUN*"
    "%APPDATA%\*RobRun*"
    "%APPDATA%\*Kefir*"
    "%TEMP%\*ROB*RUN*"
    "%TEMP%\*RobRun*"
    "%TEMP%\*Kefir*"
) do (
    if exist "%%~fD" rd /s /q "%%~fD" >nul 2>&1
)

for %%F in (
    "%PUBLIC%\Desktop\ROB RUN.lnk"
    "%PUBLIC%\Desktop\Rob Run.lnk"
    "%USERPROFILE%\Desktop\ROB RUN.lnk"
    "%USERPROFILE%\Desktop\Rob Run.lnk"
    "%USERPROFILE%\OneDrive\Desktop\ROB RUN.lnk"
    "%USERPROFILE%\OneDrive\Desktop\Rob Run.lnk"
    "%PUBLIC%\Desktop\ROB RUN.url"
    "%USERPROFILE%\Desktop\ROB RUN.url"
    "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Steam\ROB RUN.url"
) do (
    if exist "%%~F" del /f /q "%%~F" >nul 2>&1
)

for %%V in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%V:\" (
        for %%G in (
            "%%V:\Program Files (x86)\Steam\steamapps\common\ROB RUN"
            "%%V:\Program Files (x86)\Steam\steamapps\common\Rob Run"
            "%%V:\Program Files\Steam\steamapps\common\ROB RUN"
            "%%V:\SteamLibrary\steamapps\common\ROB RUN"
            "%%V:\SteamLibrary\steamapps\common\Rob Run"
            "%%V:\Steam\steamapps\common\ROB RUN"
            "%%V:\Games\Steam\steamapps\common\ROB RUN"
            "%%V:\Games\ROB RUN"
            "%%V:\ROB RUN"
        ) do (
            if exist "%%~G" rd /s /q "%%~G" >nul 2>&1
        )

        for %%S in (
            "%%V:\Program Files (x86)\Steam\steamapps"
            "%%V:\Program Files\Steam\steamapps"
            "%%V:\SteamLibrary\steamapps"
            "%%V:\Steam\steamapps"
            "%%V:\Games\Steam\steamapps"
        ) do (
            if exist "%%~S" (
                for /f "delims=" %%M in ('findstr /i /m "ROB RUN" "%%~S\appmanifest_*.acf" 2^>nul') do (
                    for /f "tokens=2 delims=_" %%I in ("%%~nM") do (
                        if exist "%%~S\shadercache\%%I" rd /s /q "%%~S\shadercache\%%I" >nul 2>&1
                        if exist "%%~S\compatdata\%%I" rd /s /q "%%~S\compatdata\%%I" >nul 2>&1
                        if exist "%%~S\workshop\content\%%I" rd /s /q "%%~S\workshop\content\%%I" >nul 2>&1
                    )
                    del /f /q "%%~M" >nul 2>&1
                )
            )
        )
    )
)

for %%K in (
    "HKCU\Software\Kefir"
    "HKCU\Software\Kefir\ROB RUN"
    "HKCU\Software\ROB RUN"
    "HKCU\Software\RobRun"
    "HKCU\Software\Unity\UnityEditor\Kefir"
    "HKCU\Software\Unity\UnityEditor\Kefir\ROB RUN"
    "HKLM\SOFTWARE\Kefir"
    "HKLM\SOFTWARE\WOW6432Node\Kefir"
    "HKLM\SOFTWARE\ROB RUN"
    "HKLM\SOFTWARE\WOW6432Node\ROB RUN"
) do (
    reg delete "%%~K" /f >nul 2>&1
)

:: ============================================================================
::  5. FULL Steam Removal (Accounts, Configs, Caches, Libraries, Registry)
:: ============================================================================
echo  ^> [Step 4/9] Removing Steam traces, login tokens, configs, and installations...

for %%D in (
    "%LOCALAPPDATA%\Steam"
    "%APPDATA%\Steam"
    "%PROGRAMDATA%\Steam"
    "%USERPROFILE%\AppData\LocalLow\Valve"
) do (
    if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
)

for %%F in (
    "%PUBLIC%\Desktop\Steam.lnk"
    "%USERPROFILE%\Desktop\Steam.lnk"
    "%USERPROFILE%\OneDrive\Desktop\Steam.lnk"
) do (
    if exist "%%~F" del /f /q "%%~F" >nul 2>&1
)
if exist "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Steam" rd /s /q "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Steam" >nul 2>&1
if exist "%AppData%\Microsoft\Windows\Start Menu\Programs\Steam" rd /s /q "%AppData%\Microsoft\Windows\Start Menu\Programs\Steam" >nul 2>&1

for %%V in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%V:\" (
        for %%B in (
            "%%V:\Program Files (x86)\Steam"
            "%%V:\Program Files\Steam"
            "%%V:\Steam"
            "%%V:\Games\Steam"
        ) do (
            if exist "%%~B" (
                if "%DEEP%"=="1" (
                    rd /s /q "%%~B" >nul 2>&1
                ) else (
                    for %%Sub in (config userdata appcache depotcache logs dumps shadercache) do (
                        if exist "%%~B\%%Sub" rd /s /q "%%~B\%%Sub" >nul 2>&1
                    )
                    del /f /q "%%~B\ssfn*" >nul 2>&1
                    del /f /q "%%~B\*.log" >nul 2>&1
                    del /f /q "%%~B\*.mdmp" >nul 2>&1
                )
            )
        )
        if "%DEEP%"=="1" (
            if exist "%%V:\SteamLibrary" rd /s /q "%%V:\SteamLibrary" >nul 2>&1
        )
    )
)

for %%K in (
    "HKCU\Software\Valve"
    "HKCU\Software\Valve\Steam"
    "HKCU\Software\Classes\steam"
    "HKCU\Software\Classes\steamlink"
    "HKLM\SOFTWARE\Valve"
    "HKLM\SOFTWARE\WOW6432Node\Valve"
    "HKLM\SOFTWARE\Classes\steam"
    "HKLM\SOFTWARE\Classes\steamlink"
    "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam"
    "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\Steam"
) do (
    reg delete "%%~K" /f >nul 2>&1
)
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Steam" /f >nul 2>&1

:: ============================================================================
::  6. Clean Epic Games, Fortnite, Riot, Blizzard, Roblox & Anti-Cheat Files
:: ============================================================================
echo  ^> [Step 5/9] Cleaning Epic, Fortnite, Riot, Blizzard, Roblox, and Anti-Cheat folders...

for %%D in (
    "%LOCALAPPDATA%\EpicGamesLauncher"
    "%LOCALAPPDATA%\FortniteGame"
    "%LOCALAPPDATA%\UnrealEngine"
    "%LOCALAPPDATA%\UnrealEngineLauncher"
    "%LOCALAPPDATA%\EasyAntiCheat"
    "%LOCALAPPDATA%\BattlEye"
    "%LOCALAPPDATA%\CrashReportClient"
    "%LOCALAPPDATA%\DBG"
    "%LOCALAPPDATA%\CEF"
    "%APPDATA%\EasyAntiCheat"
    "%APPDATA%\EpicGamesLauncher"
    "%APPDATA%\Epic Games"
    "%APPDATA%\FortniteGame"
    "%LOCALAPPDATA%\Roblox"
    "%APPDATA%\Roblox"
    "%LOCALAPPDATA%\RobloxVersions"
) do (
    if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
)

if "%DEEP%"=="1" (
    for %%D in (
        "%PROGRAMFILES%\EasyAntiCheat"
        "%PROGRAMFILES(x86)%\EasyAntiCheat"
        "%PROGRAMFILES(x86)%\EasyAntiCheat_EOS"
        "%PROGRAMFILES%\Common Files\EasyAntiCheat"
        "%PROGRAMFILES(x86)%\Common Files\EasyAntiCheat"
        "%PROGRAMFILES%\BattlEye"
        "%PROGRAMFILES(x86)%\Common Files\BattlEye"
        "%PROGRAMFILES%\Riot Vanguard"
        "%LOCALAPPDATA%\Riot Games"
        "%LOCALAPPDATA%\VALORANT"
        "%PROGRAMDATA%\EasyAntiCheat"
        "%PROGRAMDATA%\Epic"
        "%PROGRAMDATA%\Riot Games"
        "%PROGRAMFILES%\Epic Games"
        "%PROGRAMFILES(x86)%\Epic Games"
        "%PROGRAMFILES%\Common Files\Epic Games"
        "%PROGRAMFILES(x86)%\Common Files\Epic Games"
        "%LOCALAPPDATA%\Battle.net"
        "%LOCALAPPDATA%\Blizzard Entertainment"
        "%APPDATA%\Battle.net"
        "%PROGRAMDATA%\Battle.net"
        "%PROGRAMDATA%\Blizzard Entertainment"
        "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Epic Games"
        "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Fortnite"
        "%AppData%\Microsoft\Windows\Start Menu\Programs\Epic Games"
        "%AppData%\Microsoft\Windows\Start Menu\Programs\Fortnite"
    ) do (
        if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
    )

    for %%F in (
        "%PUBLIC%\Desktop\Epic Games Launcher.lnk"
        "%USERPROFILE%\Desktop\Epic Games Launcher.lnk"
        "%USERPROFILE%\OneDrive\Desktop\Epic Games Launcher.lnk"
        "%PUBLIC%\Desktop\Fortnite.lnk"
        "%USERPROFILE%\Desktop\Fortnite.lnk"
        "%USERPROFILE%\OneDrive\Desktop\Fortnite.lnk"
    ) do (
        if exist "%%~F" del /f /q "%%~F" >nul 2>&1
    )

    for %%V in (C D E F) do (
        for %%P in (
            "%%V:\Program Files\Epic Games\Fortnite\Engine\Plugins"
            "%%V:\Program Files\Epic Games\Fortnite\FortniteGame\Plugins"
            "%%V:\Program Files\Epic Games\Fortnite\FortniteGame\PersistentDownloadDir"
            "%%V:\Program Files\Epic Games\Fortnite\FortniteGame\Config"
            "%%V:\Users\%USERNAME%\AppData\Local\FortniteGame\Saved"
            "%%V:\Users\%USERNAME%\AppData\Local\EpicGamesLauncher\Saved\webcache"
            "%%V:\Users\%USERNAME%\AppData\Local\EpicGamesLauncher\Saved\Logs"
        ) do (
            if exist "%%~P" rd /s /q "%%~P" >nul 2>&1
        )
    )
)

:: ============================================================================
::  7. Registry Keys & Windows Shell / Execution Traces
:: ============================================================================
echo  ^> [Step 6/9] Cleaning remaining game, shell history, and execution trace registry keys...

for %%K in (
    "HKCU\Software\Epic Games"
    "HKCU\Software\EpicGames"
    "HKCU\Software\Roblox"
    "HKCU\Software\Blizzard Entertainment"
    "HKCU\Software\Activision"
    "HKCU\Software\Activision\Call Of Duty"
    "HKCU\Software\Facepunch Studios LTD"
    "HKCU\Software\Ubisoft"
    "HKCU\Software\Rockstar Games"
    "HKCU\Software\Mojang"
    "HKCU\Software\OverwolfElectron"
    "HKCU\Software\OverwolfPersist"
    "HKCU\Software\Classes\roblox"
    "HKCU\Software\Classes\roblox-player"
    "HKCU\Software\Classes\roblox-studio"
    "HKCU\Software\Classes\roblox-studio-auth"
    "HKCU\Software\Classes\com.epicgames.launcher"
    "HKCU\Software\Classes\amongus"
    "HKCU\Software\Classes\csgo"
    "HKCU\Software\Classes\feathermc"
    "HKLM\SOFTWARE\Epic Games"
    "HKLM\SOFTWARE\EpicGames"
    "HKLM\SOFTWARE\WOW6432Node\Epic Games"
    "HKLM\SOFTWARE\WOW6432Node\EpicGames"
    "HKLM\SOFTWARE\WOW6432Node\EasyAntiCheat"
    "HKLM\SOFTWARE\Roblox"
    "HKLM\SOFTWARE\Blizzard Entertainment"
    "HKLM\SOFTWARE\Classes\com.epicgames.launcher"
    "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Nla\Cache"
) do (
    reg delete "%%~K" /f >nul 2>&1
)

reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "EpicGamesLauncher" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Direct3D" /v WHQLClass >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\DirectInput" /f >nul 2>&1

for %%K in (
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\MountPoints2"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\BitBucket"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\RecentDocs"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\TypedPaths"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\ComDlg32\OpenSavePidlMRU"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\ComDlg32\LastVisitedPidlMRU"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\ComDlg32\LastVisitedPidlMRULegacy"
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\ComDlg32\OpenSaveMRU"
    "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache"
    "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags"
    "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\BagMRU"
    "HKCU\Software\Microsoft\Windows\Shell\Bags"
    "HKCU\Software\Microsoft\Windows\Shell\BagMRU"
    "HKCU\Software\Microsoft\Windows\ShellNoRoam\MUICache"
    "HKCU\Software\Microsoft\Windows\ActivityDataModel"
    "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Compatibility Assistant\Store"
    "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Compatibility Assistant\Persisted"
) do (
    reg delete "%%~K" /f >nul 2>&1
)

if "%DEEP%"=="1" (
    for %%C in (001 002 003) do (
        for %%D in (EasyAntiCheat EasyAntiCheatSys EasyAntiCheat_EOS BEService BEDaisy vgk vgc) do (
            reg delete "HKLM\SYSTEM\ControlSet%%C\Services\%%D" /f >nul 2>&1
        )
    )
    for %%D in (EasyAntiCheat EasyAntiCheatSys EasyAntiCheat_EOS BEService BEDaisy vgk vgc) do (
        reg delete "HKLM\SYSTEM\CurrentControlSet\Services\%%D" /f >nul 2>&1
    )

    for %%R in (
        "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
        "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"
        "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall"
    ) do (
        for /f "usebackq delims=" %%U in (`reg query "%%~R" 2^>nul`) do (
            for /f "usebackq tokens=2,*" %%A in (`reg query "%%U" /v DisplayName 2^>nul ^| findstr /i /c:"DisplayName"`) do (
                echo "%%B"| findstr /i /c:"Steam" /c:"ROB RUN" /c:"Rob Run" /c:"Epic Games" /c:"Fortnite" /c:"Easy Anti-Cheat" /c:"EasyAntiCheat" >nul
                if not errorlevel 1 reg delete "%%U" /f >nul 2>&1
            )
        )
    )
)

:: ============================================================================
::  8. Temp Files, Prefetch, Shader Caches & Browser Traces
:: ============================================================================
echo  ^> [Step 7/9] Cleaning temp files, prefetch, GPU shader caches, and browser traces...

if exist "%TEMP%" (
    for /d %%D in ("%TEMP%\*") do rd /s /q "%%~fD" >nul 2>&1
    del /f /s /q "%TEMP%\*.*" >nul 2>&1
)

if exist "%WINDIR%\Temp" (
    for /d %%D in ("%WINDIR%\Temp\*") do rd /s /q "%%~fD" >nul 2>&1
    del /f /s /q "%WINDIR%\Temp\*.*" >nul 2>&1
)

if exist "%WINDIR%\Prefetch" (
    del /f /q "%WINDIR%\Prefetch\*.pf" >nul 2>&1
)

for %%D in (
    "%LOCALAPPDATA%\D3DSCache"
    "%LOCALAPPDATA%\Microsoft\Windows\INetCache"
    "%LOCALAPPDATA%\Microsoft\Windows\INetCookies"
    "%LOCALAPPDATA%\Microsoft\Windows\History"
    "%LOCALAPPDATA%\Microsoft\Windows\Caches"
    "%LOCALAPPDATA%\Microsoft\Feeds Cache"
    "%USERPROFILE%\AppData\LocalLow\Microsoft\CryptnetUrlCache"
    "%LOCALAPPDATA%\CrashDumps"
    "%LOCALAPPDATA%\NVIDIA\GLCache"
    "%LOCALAPPDATA%\NVIDIA\DXCache"
    "%USERPROFILE%\AppData\LocalLow\NVIDIA\PerDriverVersion\DXCache"
    "%PROGRAMDATA%\NVIDIA Corporation\Drs"
    "%PROGRAMDATA%\NVIDIA Corporation\NvTelemetry"
    "%LOCALAPPDATA%\AMD\DxCache"
    "%LOCALAPPDATA%\AMD\VkCache"
    "%LOCALAPPDATA%\Packages\Microsoft.XboxGamingOverlay_8wekyb3d8bbwe\LocalCache"
    "%LOCALAPPDATA%\Packages\Microsoft.XboxGamingOverlay_8wekyb3d8bbwe\TempState"
) do (
    if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
)

if exist "%LOCALAPPDATA%\IconCache.db" (
    attrib -h -s "%LOCALAPPDATA%\IconCache.db" >nul 2>&1
    del /f /q "%LOCALAPPDATA%\IconCache.db" >nul 2>&1
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$paths=@(\"$env:LocalAppData\Google\Chrome\User Data\",\"$env:LocalAppData\Microsoft\Edge\User Data\",\"$env:AppData\Mozilla\Firefox\Profiles\",\"$env:AppData\Opera Software\Opera GX Stable\",\"$env:AppData\Opera Software\Opera Stable\"); foreach($p in $paths){ if(Test-Path $p){ Get-ChildItem -Path $p -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'steampowered|steamcommunity|steamstatic|epicgames|fortnite|unrealengine|kefir|robrun' } | ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue } } }" >nul 2>&1

:: ============================================================================
::  9. Deep Maintenance: Firewall Rules, Scheduled Tasks, Jump Lists, DNS, Logs
:: ============================================================================
if "%DEEP%"=="1" (
    echo  ^> [Step 8/9] Removing game/Steam/Rob Run firewall rules and scheduled tasks...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$pat='Steam|ROB ?RUN|RobRun|Kefir|Epic ?Games|Fortnite|Easy ?Anti-?Cheat|EpicWebHelper|EpicOnlineServices'; $rules=@(); $rules+=Get-NetFirewallRule -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match $pat }; $rules+=Get-NetFirewallApplicationFilter -ErrorAction SilentlyContinue | Where-Object { $_.Program -match $pat } | Get-NetFirewallRule -ErrorAction SilentlyContinue; $rules | Sort-Object Name -Unique | Remove-NetFirewallRule -ErrorAction SilentlyContinue" >nul 2>&1

    for /f "usebackq tokens=2 delims=," %%T in (`schtasks /query /fo csv /v /nh 2^>nul ^| findstr /i /c:"Steam" /c:"ROB RUN" /c:"RobRun" /c:"Epic Games" /c:"EpicGames" /c:"Fortnite" /c:"EasyAntiCheat" /c:"Easy Anti-Cheat"`) do (
        schtasks /delete /tn "%%~T" /f >nul 2>&1
    )

    echo  ^> [Step 9/9] Clearing Jump Lists, WER reports, DNS cache, and Event Logs...
    if exist "%APPDATA%\Microsoft\Windows\Recent\AutomaticDestinations" rd /s /q "%APPDATA%\Microsoft\Windows\Recent\AutomaticDestinations" >nul 2>&1
    if exist "%APPDATA%\Microsoft\Windows\Recent\CustomDestinations" rd /s /q "%APPDATA%\Microsoft\Windows\Recent\CustomDestinations" >nul 2>&1
    del /f /q "%APPDATA%\Microsoft\Windows\Recent\*.*" >nul 2>&1

    if exist "%PROGRAMDATA%\Microsoft\Windows\WER\Temp" rd /s /q "%PROGRAMDATA%\Microsoft\Windows\WER\Temp" >nul 2>&1
    if exist "%PROGRAMDATA%\Microsoft\Windows\WER\ReportArchive" rd /s /q "%PROGRAMDATA%\Microsoft\Windows\WER\ReportArchive" >nul 2>&1

    ipconfig /flushdns >nul 2>&1

    wevtutil cl Application >nul 2>&1
    wevtutil cl System >nul 2>&1
) else (
    echo  ^> [Step 8/9] Skipping firewall and scheduled task removal (Normal Clean)...
    echo  ^> [Step 9/9] Skipping deep logs, jump lists, and DNS flush (Normal Clean)...
)

echo.
echo  ====================================================================
echo                     %MODE_LABEL% COMPLETE
echo  ====================================================================
echo.
if "%AUTO%"=="0" (
    if "%DEEP%"=="1" (
        echo   [i] A system restart is recommended so stopped services and drivers
        echo       are fully cleared from memory.
        echo.
    )
    pause
)
endlocal
exit /b 0
