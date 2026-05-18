@echo off
:: uninstall_kill_edge.bat
:: Removes the KillMSEdge scheduled task and optionally kills the running process.

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please right-click and "Run as administrator".
    pause
    exit /b 1
)

set TASK_NAME=KillMSEdge

:: Kill the currently running pythonw.exe instance (best-effort)
taskkill /F /FI "IMAGENAME eq pythonw.exe" /FI "WINDOWTITLE eq kill_edge*" >nul 2>&1

:: Remove the scheduled task
schtasks /delete /tn "%TASK_NAME%" /f
if %errorLevel% equ 0 (
    echo [SUCCESS] Task "%TASK_NAME%" removed. Edge will no longer be blocked on startup.
) else (
    echo [INFO] Task "%TASK_NAME%" was not found (already removed?).
)

pause
