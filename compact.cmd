@echo off
rem Wrapper to call the PowerShell version of compact
powershell -ExecutionPolicy Bypass -File "%~dp0compact.ps1" %*
exit /b %ERRORLEVEL%
