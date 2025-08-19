@echo off
rem Safe wrapper for sc command - blocks dangerous service control operations
rem
rem This script blocks dangerous sc (service control) operations that can:
rem - Stop critical Windows services causing system instability
rem - Disable essential services preventing system boot
rem - Create malicious services for persistence
rem - Modify service configurations in dangerous ways
rem - Change service startup types affecting system behavior
rem
rem Only safe, read-only service query operations are allowed
rem Service modifications can severely impact system functionality

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: sc requires operation %* 1>&2
  exit /b 99
)

rem Allow only safe, read-only sc operations
if /I "%~1"=="query" goto :allow
if /I "%~1"=="queryex" goto :allow
if /I "%~1"=="qc" goto :allow
if /I "%~1"=="qdescription" goto :allow
if /I "%~1"=="qfailure" goto :allow

rem Block all other service control operations
echo Blocked: sc %* 1>&2
echo Allowed: sc query, queryex, qc, qdescription, qfailure (read-only operations) 1>&2
exit /b 99

:allow
sc %*
