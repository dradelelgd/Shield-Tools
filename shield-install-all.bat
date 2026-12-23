@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title Shield - build and install all v1
set "T=[fd0c:8fff:88c6:a700:af81:b75:fcbf:6ee3]:5555"
set "LOG=%~dp0shield-install-log.txt"
set "ROOT=%~dp0.."
set "NH12=%ROOT%\nilehome launcher\NileHome-v1.2\out\NileHome-v1.2.apk"
set "EST=%ROOT%\EnglishStarsTV\EnglishStarsTV-v1\out\EnglishStarsTV-v1.apk"
set "NPT=%ROOT%\NILEPLAY\Android\NilePlayTV-v2.7.apk"
set "ADB=adb"
if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
echo Shield install-all log > "%LOG%"

echo.
echo   [1/4] Building NileHome v1.2 (white focus frame) ...
if not exist "%NH12%" ( pushd "%ROOT%\nilehome launcher\NileHome-v1.2-patch" & call make-v1.2.bat < nul & popd )
if exist "%NH12%" ( echo NileHome 1.2 built>>"%LOG%" ) else ( echo NileHome 1.2 BUILD FAILED>>"%LOG%" )

echo   [2/4] Building English Stars TV v1 ...
if not exist "%EST%" ( pushd "%ROOT%\EnglishStarsTV\EnglishStarsTV-v1" & call build.bat < nul & popd )
if exist "%EST%" ( echo EnglishStars built>>"%LOG%" ) else ( echo EnglishStars BUILD FAILED>>"%LOG%" )

echo   [3/4] Connecting to the Shield ...
set /a N=0
:wait
"%ADB%" connect %T% >> "%LOG%" 2>&1
"%ADB%" -s %T% shell getprop sys.boot_completed 2>nul | findstr "1" >nul && goto go
set /a N+=1
if !N! geq 24 ( echo   Could not connect to the Shield. & echo CONNECT FAILED>>"%LOG%" & pause & exit /b 1 )
timeout /t 5 /nobreak >nul
goto wait

:go
echo   Setting time zone to Riyadh (for day/night theme and prayer times) ...
"%ADB%" -s %T% shell settings put global auto_time_zone 0 >> "%LOG%" 2>&1
"%ADB%" -s %T% shell service call alarm 3 s16 Asia/Riyadh >> "%LOG%" 2>&1
"%ADB%" -s %T% shell settings put global auto_time 1 >> "%LOG%" 2>&1
"%ADB%" -s %T% shell date >> "%LOG%" 2>&1
echo   [4/4] Installing on the Shield ...
for %%A in ("%NPT%" "%EST%" "%NH12%") do (
  if exist %%A (
    echo   installing %%~nxA
    echo == %%~nxA>>"%LOG%"
    "%ADB%" -s %T% install -r %%A >> "%LOG%" 2>&1
  ) else ( echo MISSING %%~nxA>>"%LOG%" )
)
"%ADB%" -s %T% shell appops set com.nilehome.launcher SYSTEM_ALERT_WINDOW allow >> "%LOG%" 2>&1
"%ADB%" -s %T% shell am start -n com.nilehome.launcher/.MainActivity >> "%LOG%" 2>&1
echo ALL DONE>>"%LOG%"
echo.
echo   Finished.
timeout /t 15
