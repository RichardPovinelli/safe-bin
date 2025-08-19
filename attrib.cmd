@echo off
rem Wrapper to call the PowerShell version of attrib
powershell -ExecutionPolicy Bypass -File "%~dp0attrib.ps1" %*
exit /b %ERRORLEVEL%
