@echo off
rem Safe wrapper for rmdir command - whitelist approach for single empty directory removal
rem
rem This script uses a whitelist security model that ONLY allows:
rem - Single directory argument with no flags or switches
rem - Directory must exist and be empty
rem - No wildcards, no recursive operations, no quiet mode
rem
rem All other operations are blocked by default (whitelist security model)
rem This provides maximum safety by explicitly defining what is allowed

setlocal enabledelayedexpansion

rem Whitelist check: Must have exactly one argument
if "%~1"=="" (
  echo Blocked by safe-bin: rmdir requires exactly one directory name 1>&2
  exit /b 99
)

rem Check for any flags or switches (anything starting with / or -)
for %%A in (%*) do (
  set "arg=%%~A"
  echo !arg! | findstr /R "^[-/]" >nul && (
    echo Blocked by safe-bin: rmdir no flags allowed %* 1>&2
    exit /b 99
  )
)

rem Whitelist check: No wildcards allowed
echo %* | findstr /R "[\*\?]" >nul && (
  echo Blocked by safe-bin: rmdir no wildcards allowed %* 1>&2
  exit /b 99
)

rem Count arguments - must be exactly one
set "count=0"
for %%A in (%*) do (
  set /a count+=1
  set "target=%%~fA"
)

rem Whitelist check: Require exactly one argument
if %count% NEQ 1 (
  echo Blocked by safe-bin: rmdir accepts exactly one directory name only %* 1>&2
  exit /b 99
)

rem Whitelist check: Directory must exist
if not exist "%target%" (
  echo Blocked by safe-bin: directory not found: %target% 1>&2
  exit /b 99
)

rem Whitelist check: Must be a directory, not a file
if not exist "%target%\NUL" (
  echo Blocked by safe-bin: not a directory: %target% 1>&2
  exit /b 99
)

rem Whitelist check: Directory must be empty (check for any files or subdirectories)
dir /b "%target%" 2>nul | findstr "." >nul && (
  echo Blocked by safe-bin: directory not empty: %target% 1>&2
  exit /b 99
)

rem Whitelist approved: Remove the single empty directory
rmdir "%target%"
