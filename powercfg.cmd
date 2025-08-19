@echo off
rem Safe wrapper for powercfg command - blocks dangerous power configuration changes
rem
rem This script blocks dangerous powercfg operations that can:
rem - Disable hibernation affecting system recovery
rem - Modify power schemes causing performance issues
rem - Change sleep settings affecting system availability
rem - Disable wake timers disrupting scheduled operations
rem - Modify USB power settings affecting device functionality
rem - Change processor power management affecting performance
rem
rem Only safe, read-only power information queries are allowed
rem Power configuration changes can affect system stability and availability

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: powercfg requires operation %* 1>&2
  exit /b 99
)

rem Allow only safe, read-only powercfg operations
if /I "%~1"=="/L" goto :allow
if /I "%~1"=="/LIST" goto :allow
if /I "%~1"=="/Q" goto :allow
if /I "%~1"=="/QUERY" goto :allow
if /I "%~1"=="/A" goto :allow
if /I "%~1"=="/AVAILABLESLEEPSTATES" goto :allow
if /I "%~1"=="/DEVICEQUERY" goto :allow

rem Block all other powercfg operations (change, create, delete, etc.)
echo Blocked: powercfg %* 1>&2
echo Allowed: powercfg /L, /Q, /A, /DEVICEQUERY (read-only operations) 1>&2
exit /b 99

:allow
powercfg %*
