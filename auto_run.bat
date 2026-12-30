@echo off
setlocal
cd /d "%~dp0"
if not exist logs mkdir logs
set "LOG=logs\auto_run.log"

echo [%DATE% %TIME%] start >> "%LOG%"

if not exist ".git" (
  echo [%DATE% %TIME%] ERROR: not a git repository. Put this file in the cloned repo folder. >> "%LOG%"
  exit /b 1
)

py screener.py > logs\last_screen.log 2>&1
if errorlevel 1 goto :screen_failed

git add docs >> "%LOG%" 2>&1
git commit -m "auto update %DATE% %TIME%" >> "%LOG%" 2>&1
if errorlevel 1 goto :nothing_new

git push >> "%LOG%" 2>&1
if errorlevel 1 goto :push_failed

echo [%DATE% %TIME%] published >> "%LOG%"
exit /b 0

:screen_failed
echo [%DATE% %TIME%] ERROR: screener failed. See logs\last_screen.log >> "%LOG%"
exit /b 1

:nothing_new
echo [%DATE% %TIME%] nothing to commit, or commit failed. >> "%LOG%"
exit /b 0

:push_failed
echo [%DATE% %TIME%] ERROR: git push failed. Check network and GitHub login. >> "%LOG%"
exit /b 1
