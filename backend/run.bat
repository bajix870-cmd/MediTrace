@echo off
cd /d "%~dp0"
where py >nul 2>nul
if not errorlevel 1 (
  py server.py
  goto :finished
)
python server.py
:finished
if errorlevel 1 (
  echo.
  echo Python 3.10 or newer is required to start the MediTrace backend.
)
pause
