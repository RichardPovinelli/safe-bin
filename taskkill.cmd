@echo off
echo Blocked: taskkill %* 1>&2
exit /b 99
