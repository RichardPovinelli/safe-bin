@echo off
rem Safe wrapper for Remove-Item PowerShell cmdlet - calls the PowerShell implementation
rem This batch file provides cmd.exe compatibility for the Remove-Item.ps1 safe wrapper

setlocal

rem Call the PowerShell implementation with all arguments
powershell.exe -ExecutionPolicy Bypass -File "%~dp0Remove-Item.ps1" %*

rem Exit with the same code as PowerShell
exit /b %ERRORLEVEL%
