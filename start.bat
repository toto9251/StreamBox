@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1
set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"
cd /d "%~dp0"
title StreamBox (ssto-dl)

set "VPY=%~dp0venv\Scripts\python.exe"

echo ==========================================================
echo        StreamBox (ssto-dl) - Launcher
echo ==========================================================
echo [*] Working folder: %CD%
echo.

if not exist "%VPY%" (
    echo [!] No virtual environment found. Running setup...
    echo.
    call "%~dp0setup.bat"
)

if not exist "%VPY%" (
    echo.
    echo [!] FATAL: venv\Scripts\python.exe does not exist.
    echo [!] The setup did not finish. Read the messages above.
    goto :ende
)

echo [*] Checking installed modules...
"%VPY%" -c "import questionary, rich, httpx, selectolax, patchright, yt_dlp" >nul 2>&1
if errorlevel 1 (
    echo [!] Some modules are missing. Installing from requirements.txt...
    "%VPY%" -m pip install --upgrade pip
    "%VPY%" -m pip install -r "%~dp0requirements.txt"
    if errorlevel 1 (
        echo.
        echo [!] FATAL: Could not install the dependencies.
        goto :ende
    )
)
echo [+] All modules are available.
echo.

"%VPY%" "%~dp0main.py" %*
set "RC=%ERRORLEVEL%"

echo.
if not "%RC%"=="0" (
    echo [!] The program stopped with error code %RC%.
) else (
    echo [+] The program finished normally.
)

:ende
echo.
echo ==========================================================
pause
