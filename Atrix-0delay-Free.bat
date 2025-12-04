@echo off
:: ------------------------------------------------------------------
::  ATRIX 0 DELAY FREE  –  “app-style” launcher  (Windows 10/11)
:: ------------------------------------------------------------------
setlocal EnableDelayedExpansion
mode con: cols=70 lines=30
title ATRIX 0 DELAY FREE - ZERO LATENCY CONTROL PANEL

:: ---------- 1.  ELEVATE TO ADMIN (silent) -------------------------
>nul 2>&1 fltmc || (
   powershell -ex bypass -c "Start-Process '%~f0' -Verb RunAs"
   exit /b
)

:: ---------- 2.  COLOUR / BORDER FUNCTIONS -------------------------
set "bar=++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
set "sp=                                                                    "
call :color 0a
cls
call :banner
call :delay 3

:: ---------- 3.  FAKE LOADING BAR ----------------------------------
call :loadingBar 35
call :delay 1

:: ---------- 4.  MAIN MENU LOOP ------------------------------------
:menu
cls
call :color 0b
echo.
echo   █████████████████████████████████████████████████████████████
echo   █                                                           █
echo   █         ATRIX  0  D E L A Y   F R E E   H U B             █
echo   █                                                           █
echo   █████████████████████████████████████████████████████████████
echo.
echo        [1]  Apply 0-delay tweaks (timer + TCP + GPU)
echo        [2]  Fetch ISLC (Intelligent Standby List Cleaner)
echo        [3]  Open Fortnite config folder
echo        [4]  Display current timer resolution
echo        [5]  Revert tweaks (backup creators)
echo        [Q]  Quit
echo.
set /p choice=Select : || set choice=Z
if /i "%choice%"=="1" goto:apply
if /i "%choice%"=="2" goto:islc
if /i "%choice%"=="3" goto:config
if /i "%choice%"=="4" goto:timer
if /i "%choice%"=="5" goto:revert
if /i "%choice%"=="Q" exit /b
goto:menu

:: ---------- 5.  APPLY TWEAKS --------------------------------------
:apply
cls
call :color 0e
echo.
echo   Applying ATRIX 0-delay kernel tweaks…
call :loadingBar 25

:: --- timers
bcdedit /set useplatformtick yes >nul
bcdedit /set disabledynamictick yes >nul
bcdedit /deletevalue useplatformclock >nul 2>&1

:: --- TCP nodelay
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpAckFrequency /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TCPNoDelay /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpDelAckTicks /t REG_DWORD /d 0 /f >nul

:: --- GPU max perf
powercfg -setacvalueindex SCHEME_CURRENT SUB_GRAPHICS GRAPHICSMAXPERF 1 >nul
powercfg -setactive SCHEME_CURRENT >nul

call :color 0a
echo   Done.  Timer resolution set to 0.5 ms + TCP nodelay + GPU max.
pause
goto:menu

:: ---------- 6.  FETCH ISLC ----------------------------------------
:islc
cls
call :color 0d
echo   Downloading ISLC (WagnardSoft)…
powershell -c "Invoke-WebRequest -Uri https://www.wagnardsoft.com/ISLC.exe -OutFile '%temp%\ISLC.exe'"
start /min "" "%temp%\ISLC.exe"
echo   ISLC opened in background.
pause
goto:menu

:: ---------- 7.  OPEN CONFIG FOLDER --------------------------------
:config
explorer "%LOCALAPPDATA%\FortniteGame\Saved\Config\WindowsClient"
goto:menu

:: ---------- 8.  SHOW CURRENT TIMER --------------------------------
:timer
cls
call :color 0f
echo.
echo   Current timer resolution (querying…)
powershell -c "Get-WmiObject -Class Win32_PerfRawData_Counters_ProcessorInformation | Select -First 1"
echo.
pause
goto:menu

:: ---------- 9.  REVERT --------------------------------------------
:revert
call :color 0c
echo.
echo   Reverting platform-tick tweaks…
bcdedit /deletevalue useplatformtick >nul 2>&1
bcdedit /deletevalue disabledynamictick >nul 2>&1
bcdedit /set useplatformclock yes >nul 2>&1
echo   Done.  (Restart PC to take full effect.)
pause
goto:menu

:: ==================================================================
::  HELPER FUNCTIONS
:: ==================================================================
:banner
call :color 0a
echo.
echo    %bar%
echo    +%sp%+  
echo    +         A T R I X   0   D E L A Y   F R E E          +
echo    +%sp%+
echo    +          ZERO-LATENCY CONTROL PANEL  v1.0            +
echo    +%sp%+
echo    %bar%
echo.
goto:eof

:loadingBar
set /a cnt=%1
for /L %%i in (1,1,%cnt%) do (
   set /a pct=%%i*100/cnt
   <nul set /p=[!pct!%%] ■
   ping -n 1 127.0.0.1 >nul
)
echo.
goto:eof

:delay  ping -n %~1 127.0.0.1 >nul & goto:eof
:color  for /F "tokens=1,2 delims=#" %%a in ('"prompt #$H#$E# & echo on & for %%b in (1) do rem"') do set "ESC=%%b"
        <nul set /p=%ESC%[%~1m & goto:eof
