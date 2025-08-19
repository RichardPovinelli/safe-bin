@echo off
rem Wrapper to call the PowerShell version of defrag
powershell -ExecutionPolicy Bypass -File "%~dp0defrag.ps1" %*
exit /b %ERRORLEVEL%
