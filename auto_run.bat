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
if errorlevel 1 echo [%DATE% %TIME%] nothing new to commit, or commit failed. Trying push anyway. >> "%LOG%"

rem Fetch remote changes first. On a conflict, keep our newly generated files.
git pull --rebase --autostash -X theirs >> "%LOG%" 2>&1
if errorlevel 1 goto :pull_failed

git push >> "%LOG%" 2>&1
if errorlevel 1 goto :push_failed

echo [%DATE% %TIME%] published >> "%LOG%"
exit /b 0

:screen_failed
echo [%DATE% %TIME%] ERROR: screener failed. See logs\last_screen.log >> "%LOG%"
exit /b 1

:pull_failed
git rebase --abort >> "%LOG%" 2>&1
echo [%DATE% %TIME%] ERROR: git pull --rebase failed. Run git status in the repo folder. >> "%LOG%"
exit /b 1

:push_failed
echo [%DATE% %TIME%] ERROR: git push failed. Check network and GitHub login. >> "%LOG%"
exit /b 1
