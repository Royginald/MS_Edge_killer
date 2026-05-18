@echo off
:: install_kill_edge.bat
:: Run this ONCE as Administrator to register kill_edge.py as a startup task.
:: It will launch silently (no window) at every Windows login.

:: ── Check for Administrator rights ──────────────────────────────────────────
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

:: ── Locate Python ────────────────────────────────────────────────────────────
where pythonw.exe >nul 2>&1
if %errorLevel% neq 0 (
    where python.exe >nul 2>&1
    if %errorLevel% neq 0 (
        echo [ERROR] Python not found on PATH.
        echo         Install Python from https://www.python.org/downloads/
        echo         Make sure to tick "Add Python to PATH" during install.
        pause
        exit /b 1
    )
    :: Fall back to python.exe (will briefly flash a console window)
    set PYTHON_EXE=python.exe
) else (
    :: pythonw.exe runs with NO console window — ideal for background tasks
    set PYTHON_EXE=pythonw.exe
)

:: ── Paths ────────────────────────────────────────────────────────────────────
:: Script lives in the same folder as this batch file
set SCRIPT_DIR=%~dp0
set SCRIPT_PATH=%SCRIPT_DIR%kill_edge.py

if not exist "%SCRIPT_PATH%" (
    echo [ERROR] kill_edge.py not found at: %SCRIPT_PATH%
    echo         Make sure kill_edge.py is in the same folder as this batch file.
    pause
    exit /b 1
)

:: ── Register Task Scheduler job ──────────────────────────────────────────────
set TASK_NAME=KillMSEdge

:: Delete any previous version of the task first (ignore errors)
schtasks /delete /tn "%TASK_NAME%" /f >nul 2>&1

:: Create new task:
::   /SC ONLOGON   — triggers at every user login
::   /DELAY 0001:00 — 1-minute delay so the desktop is fully loaded first
::   /RL HIGHEST   — run with highest available privileges (needed for taskkill /F)
::   /IT           — only run when user is logged in (interactive)
schtasks /create ^
  /tn "%TASK_NAME%" ^
  /tr "\"%PYTHON_EXE%\" \"%SCRIPT_PATH%\"" ^
  /sc ONLOGON ^
  /delay 0001:00 ^
  /rl HIGHEST ^
  /it ^
  /f

if %errorLevel% equ 0 (
    echo.
    echo [SUCCESS] Task "%TASK_NAME%" registered!
    echo           kill_edge.py will start automatically at next login.
    echo.
    echo           Log file:  %SCRIPT_DIR%kill_edge.log
    echo           To remove: schtasks /delete /tn "%TASK_NAME%" /f
    echo.
) else (
    echo [ERROR] Failed to create scheduled task. errorLevel=%errorLevel%
)

pause
