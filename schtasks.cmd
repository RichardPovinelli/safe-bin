@echo off
rem Safe wrapper for schtasks command - blocks dangerous scheduled task operations
rem
rem This script blocks dangerous schtasks operations that can:
rem - Create malicious scheduled tasks for persistence
rem - Modify existing system tasks disrupting functionality
rem - Delete critical system tasks affecting operations
rem - Change task schedules and execution parameters
rem - Run tasks with elevated privileges
rem - Execute arbitrary commands through task scheduler
rem
rem Only safe, read-only task information queries are allowed
rem Task modifications can be used for malicious persistence

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: schtasks requires operation %* 1>&2
  exit /b 99
)

rem Allow only safe, read-only schtasks operations
if /I "%~1"=="/Query" goto :allow

rem Block all other schtasks operations (Create, Delete, Change, Run, End)
echo Blocked: schtasks %* 1>&2
echo Allowed: schtasks /Query (read-only task information) 1>&2
exit /b 99

:allow
schtasks %*
