@echo off
setlocal
cd /d "%~dp0"

if not exist "auto_run.bat" (
  echo auto_run.bat not found in this folder.
  goto :end
)
if not exist ".git" (
  echo This folder is not a git repository. Run this file from the cloned repo folder.
  goto :end
)

schtasks /create /tn "KB Screener 1100" /tr "\"%~dp0auto_run.bat\"" /sc weekly /d MON,TUE,WED,THU,FRI /st 11:00 /f
schtasks /create /tn "KB Screener 1450" /tr "\"%~dp0auto_run.bat\"" /sc weekly /d MON,TUE,WED,THU,FRI /st 14:50 /f

echo.
echo Registered: weekdays 11:00 and 14:50.
echo The PC must be on and you must be logged in at those times.
echo Check:  schtasks /query /tn "KB Screener 1100"
echo Log:    logs\auto_run.log

:end
pause
