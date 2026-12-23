@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title Shield - build and install v2 (NileHome 1.3 + Family Quiz 1 + NilePlay TV 2.8)
set "T=[fd0c:8fff:88c6:a700:af81:b75:fcbf:6ee3]:5555"
set "LOG=%~dp0shield-install-v2-log.txt"
set "ROOT=%~dp0.."
set "NH=%ROOT%\nilehome launcher\NileHome-v1.3\out\NileHome-v1.3.apk"
set "QZ=%ROOT%\NileQuiz\NileQuiz-v1\out\NileQuiz-v1.apk"
set "NP=%ROOT%\NILEPLAY\Android\NilePlayTV-v2.8\out\NilePlayTV-v2.8.apk"
set "ADB=adb"
if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
echo Shield install v2 log > "%LOG%"

echo.
echo   [1/4] Building NileHome v1.3 ...
if not exist "%NH%" ( pushd "%ROOT%\nilehome launcher\NileHome-v1.3-patch" & call make-v1.3.bat < nul & popd )
if exist "%NH%" ( echo NileHome 1.3 built>>"%LOG%" ) else ( echo NileHome 1.3 BUILD FAILED>>"%LOG%" )

echo   [2/4] Building Family Quiz v1 ...
if not exist "%QZ%" ( pushd "%ROOT%\NileQuiz\NileQuiz-v1" & call build.bat < nul & popd )
if exist "%QZ%" ( echo Quiz built>>"%LOG%" ) else ( echo Quiz BUILD FAILED>>"%LOG%" )

echo   [3/4] Building NilePlay TV v2.8 ...
if not exist "%NP%" ( pushd "%ROOT%\NILEPLAY\Android\NilePlayTV-v2.8" & call build.bat < nul & popd )
if exist "%NP%" ( echo NilePlay 2.8 built>>"%LOG%" ) else ( echo NilePlay 2.8 BUILD FAILED>>"%LOG%" )

echo   [4/4] Installing on the Shield ...
"%ADB%" connect %T% >> "%LOG%" 2>&1
for %%A in ("%NP%" "%NH%" "%QZ%") do (
  if exist %%A (
    echo   installing %%~nxA
    echo == %%~nxA>>"%LOG%"
    "%ADB%" -s %T% install -r %%A >> "%LOG%" 2>&1
  ) else ( echo MISSING %%~nxA>>"%LOG%" )
)
"%ADB%" -s %T% shell am start -n com.nilehome.launcher/.MainActivity >> "%LOG%" 2>&1
echo ALL DONE>>"%LOG%"
echo.
echo   Finished.
pause
