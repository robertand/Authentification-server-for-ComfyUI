@echo off
cd /d "%~dp0"
set PY=python
python --version >nul 2>nul
if errorlevel 1 set PY=py -3
%PY% --version >nul 2>nul
if errorlevel 1 (
  echo Python 3.x is required but was not found.
  echo Install Python 3.10 or newer, then run this file again.
  pause
  exit /b 1
)
echo Starting Plugin Server (ports 8200 / 8201)...
%PY% plugin_server.py
pause
