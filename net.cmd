@echo off
rem Safe wrapper for net command - blocks dangerous network and user operations
rem
rem This script blocks dangerous net operations that can:
rem - Create, modify, or delete user accounts affecting security
rem - Change user passwords and permissions
rem - Modify network shares and access controls
rem - Stop or start critical network services
rem - Change system time and configuration
rem - Manage group memberships and security settings
rem
rem Only safe, read-only information commands are allowed
rem Net command modifications can compromise system security

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: net requires operation %* 1>&2
  exit /b 99
)

rem Allow only safe, read-only net operations
if /I "%~1"=="view" goto :allow
if /I "%~1"=="time" if "%~2"=="" goto :allow
if /I "%~1"=="statistics" goto :allow
if /I "%~1"=="config" goto :allow
if /I "%~1"=="accounts" if "%~2"=="" goto :allow

rem Block all other net operations (user, share, group, etc.)
echo Blocked: net %* 1>&2
echo Allowed: net view, net time (display only), net statistics, net config, net accounts (display only) 1>&2
exit /b 99

:allow
net %*
