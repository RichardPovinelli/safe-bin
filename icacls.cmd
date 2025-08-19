@echo off
rem Safe wrapper for icacls command - blocks dangerous permission changes
rem
rem This script blocks dangerous icacls operations that can:
rem - Modify file and directory permissions affecting security
rem - Remove access controls from critical system files
rem - Grant excessive permissions to unauthorized users
rem - Change ownership and inheritance settings
rem - Compromise system security through permission escalation
rem
rem Only safe, read-only permission viewing is allowed
rem Permission changes can severely impact system security

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: icacls requires file/directory specification %* 1>&2
  exit /b 99
)

rem Count arguments to check for modification operations
set "argcount=0"
for %%A in (%*) do set /a argcount+=1

rem If more than one argument, likely trying to modify permissions
if %argcount% GTR 1 (
  rem Check for common modification patterns
  echo %* | findstr /I " /grant" >nul && goto :block
  echo %* | findstr /I " /deny" >nul && goto :block
  echo %* | findstr /I " /remove" >nul && goto :block
  echo %* | findstr /I " /setowner" >nul && goto :block
  echo %* | findstr /I " /inheritance" >nul && goto :block
  echo %* | findstr /I " /reset" >nul && goto :block
  echo %* | findstr /I " /restore" >nul && goto :block
  echo %* | findstr /I " /save" >nul && goto :block
)

rem Allow read-only permission viewing (single argument)
icacls %*
exit /b %ERRORLEVEL%

:block
echo Blocked: icacls permission modification not allowed %* 1>&2
echo Use icacls filename to view permissions only 1>&2
exit /b 99
