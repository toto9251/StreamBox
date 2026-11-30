@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1
cd /d "%~dp0"
title StreamBox Diagnose

echo === 1. Ordner ===
echo %CD%
echo.

echo === 2. Windows Version ===
ver
echo.

echo === 3. Welches python wird gefunden ===
where python 2>nul
where py 2>nul
echo.

echo === 4. Store Alias Kontrolle ===
python -c "import sys; print(sys.executable)" 2>nul
echo.

echo === 5. venv vorhanden ===
if exist "venv\Scripts\python.exe" (
    echo JA
    venv\Scripts\python.exe --version
) else (
    echo NEIN - venv fehlt komplett
)
echo.

echo === 6. Installierte Pakete im venv ===
if exist "venv\Scripts\python.exe" venv\Scripts\python.exe -m pip list
echo.

echo === 7. Import Test ===
if exist "venv\Scripts\python.exe" venv\Scripts\python.exe -c "import questionary, rich, httpx, selectolax, patchright, yt_dlp; print('ALLE MODULE OK')"
echo.

echo === 8. ffmpeg ===
where ffmpeg 2>nul || echo ffmpeg fehlt im PATH
echo.

pause
