@echo off
schtasks /delete /tn "KB Screener 1100" /f
schtasks /delete /tn "KB Screener 1450" /f
echo.
echo Removed.
pause
