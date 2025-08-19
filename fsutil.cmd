@echo off
rem Safe wrapper for fsutil command - blocks dangerous file system operations
rem
rem This script blocks dangerous fsutil subcommands that can:
rem - Modify file system structures and cause corruption
rem - Change disk quotas and space allocation
rem - Manipulate USN journal and file system metadata
rem - Perform low-level disk operations that can cause data loss
rem - Modify file system behavior in ways that affect stability
rem
rem fsutil has many subcommands, most of which can cause system issues
rem Only safe, read-only information commands are allowed

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: fsutil requires subcommand %* 1>&2
  exit /b 99
)

rem Allow only safe, read-only fsutil operations
if /I "%~1"=="volume" if /I "%~2"=="diskfree" goto :allow
if /I "%~1"=="volume" if /I "%~2"=="list" goto :allow
if /I "%~1"=="fsinfo" if /I "%~2"=="drives" goto :allow
if /I "%~1"=="fsinfo" if /I "%~2"=="drivetype" goto :allow
if /I "%~1"=="fsinfo" if /I "%~2"=="volumeinfo" goto :allow

rem Block all other fsutil operations
echo Blocked: fsutil %* 1>&2
echo Allowed: fsutil volume diskfree, fsutil volume list, fsutil fsinfo drives/drivetype/volumeinfo 1>&2
exit /b 99

:allow
fsutil %*
