@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title Shield - remove Netflix and Input Viewer v1.2
set "T=[fd0c:8fff:88c6:a700:af81:b75:fcbf:6ee3]:5555"
set "LOG=%~dp0shield-remove-log.txt"
set "PK=%~dp0shield-packages.txt"
set "ADB=adb"
if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
echo Shield remove-apps log v1.2 > "%LOG%"
echo.
echo   Connecting to the Shield ...
"%ADB%" connect %T% >> "%LOG%" 2>&1
"%ADB%" -s %T% shell pm list packages > "%PK%" 2>> "%LOG%"
findstr /i "package:" "%PK%" >nul || ( echo   Could not read the Shield apps. & echo LIST FAILED>>"%LOG%" & pause & exit /b 1 )

echo   Removing ...
for /f "usebackq tokens=2 delims=:" %%P in (`findstr /i "netflix inputview remotelocator" "%PK%"`) do (
  echo   %%P
  echo == %%P>>"%LOG%"
  "%ADB%" -s %T% shell pm uninstall --user 0 %%P >> "%LOG%" 2>&1
)
echo ---- all packages ---->>"%LOG%"
type "%PK%" >> "%LOG%"
echo.
echo   Finished.
pause
