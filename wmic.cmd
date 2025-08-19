@echo off
rem Safe wrapper for wmic command - blocks dangerous system modification operations
rem
rem This script blocks dangerous wmic operations that can:
rem - Terminate critical processes causing system instability
rem - Modify system configurations and registry settings
rem - Change user accounts and security settings
rem - Disable services and system components
rem - Execute arbitrary commands through WMI
rem - Modify startup programs and system behavior
rem
rem Only safe, read-only information queries are allowed
rem WMIC modifications can severely impact system functionality

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: wmic requires class specification %* 1>&2
  exit /b 99
)

rem Allow only safe, read-only wmic operations with specific verbs
echo %* | findstr /I " get " >nul && goto :allow
echo %* | findstr /I " list " >nul && goto :allow

rem Block all other wmic operations (delete, call, create, etc.)
echo Blocked: wmic %* 1>&2
echo Allowed: wmic [class] get [properties], wmic [class] list [options] (read-only) 1>&2
exit /b 99

:allow
wmic %*
