@echo off
setlocal
cd /d "%~dp0"
title Shield - NileHome 1.4 (screensaver of the day)
set "T=[fd0c:8fff:88c6:a700:af81:b75:fcbf:6ee3]:5555"
set "LOG=%~dp0shield-install-v3-log.txt"
set "ROOT=%~dp0.."
set "NH=%ROOT%\nilehome launcher\NileHome-v1.4\out\NileHome-v1.4.apk"
set "ADB=adb"
if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
echo Shield install v3 log > "%LOG%"
echo.
echo   [1/2] Building NileHome v1.4 ...
if not exist "%NH%" ( pushd "%ROOT%\nilehome launcher\NileHome-v1.4-patch" & call make-v1.4.bat < nul & popd )
if exist "%NH%" ( echo NileHome 1.4 built>>"%LOG%" ) else ( echo NileHome 1.4 BUILD FAILED>>"%LOG%" & echo   Build failed. & pause & exit /b 1 )
echo   [2/2] Installing and setting the screensaver ...
"%ADB%" connect %T% >> "%LOG%" 2>&1
"%ADB%" -s %T% install -r "%NH%" >> "%LOG%" 2>&1
"%ADB%" -s %T% shell settings put secure screensaver_enabled 1 >> "%LOG%" 2>&1
"%ADB%" -s %T% shell settings put secure screensaver_components com.nilehome.launcher/.WallDream >> "%LOG%" 2>&1
"%ADB%" -s %T% shell settings get secure screensaver_components >> "%LOG%" 2>&1
"%ADB%" -s %T% shell am start -n com.nilehome.launcher/.MainActivity >> "%LOG%" 2>&1
echo ALL DONE>>"%LOG%"
echo.
echo   Finished.
pause
