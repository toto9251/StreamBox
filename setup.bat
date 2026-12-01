@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul 2>&1
cd /d "%~dp0"
title StreamBox (ssto-dl) - Automated Setup
echo ==========================================================
echo        StreamBox (ssto-dl) - Automated Setup
echo ==========================================================
echo.

:: 1. Find a real Python 3.10+ interpreter
set "PY_CMD="
python -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>&1
if %ERRORLEVEL% equ 0 (
    set "PY_CMD=python"
) else (
    py -3 -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        set "PY_CMD=py -3"
    )
)

if "%PY_CMD%"=="" (
    echo [!] ERROR: Python 3.10+ was not found on your system.
    echo [!] Please install Python from https://www.python.org/downloads/
    echo [!] IMPORTANT: Check "Add Python to PATH" during installation.
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('%PY_CMD% --version 2^>^&1') do set "PYTHON_VER=%%i"
echo [+] Found %PYTHON_VER% using: %PY_CMD%
echo.

:: 2. Create virtual environment
if not exist "venv\Scripts\python.exe" (
    echo [*] Creating virtual environment...
    %PY_CMD% -m venv venv
    if !ERRORLEVEL! neq 0 (
        echo [!] Failed to create virtual environment.
        pause
        exit /b 1
    )
    echo [+] Virtual environment created.
) else (
    echo [+] Virtual environment already exists.
)
echo.

:: 3. Upgrade pip and install dependencies
echo [*] Upgrading pip...
venv\Scripts\python.exe -m pip install --upgrade pip >nul 2>&1
echo [*] Installing dependencies from requirements.txt...
venv\Scripts\python.exe -m pip install -r requirements.txt
if !ERRORLEVEL! neq 0 (
    echo [!] Failed to install dependencies.
    pause
    exit /b 1
)
echo.

echo [*] Installing StreamBox package...
venv\Scripts\python.exe -m pip install -e . --no-build-isolation >nul 2>&1
if !ERRORLEVEL! neq 0 (
    venv\Scripts\python.exe -m pip install -e .
)
echo.

:: 4. Install patchright browser
echo [*] Installing Patchright browser chromium...
venv\Scripts\python.exe -m patchright install chromium
echo.

:: 5. Check FFmpeg
echo [*] Checking FFmpeg...
where ffmpeg >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo [!] FFmpeg not found in PATH.
    echo [*] Trying to install via winget...
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
) else (
    echo [+] FFmpeg is available.
)

echo.
echo ==========================================================
echo [+] Setup completed successfully.
echo [+] You can now launch the app with start.bat
echo ==========================================================
echo.
pause