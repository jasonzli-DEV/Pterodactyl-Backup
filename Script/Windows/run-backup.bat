@echo off
REM Batch file to run the Minecraft Server Backup Script

echo Starting Minecraft Server Backup...
powershell.exe -ExecutionPolicy Bypass -File "%~dp0backup-servers.ps1"

REM Uncomment the line below if you want the window to pause after execution
REM pause
