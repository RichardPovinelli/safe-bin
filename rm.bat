@echo off
rem Safe wrapper for rm command (Unix-style delete) - whitelist approach for single file removal
rem
rem This script uses a whitelist security model that ONLY allows:
rem - Single file deletion with no flags/switches
rem - File must exist and not be a directory
rem - No wildcards, no multiple targets, no recursive operations
rem
rem All other operations are blocked by default (whitelist security model)
rem This provides maximum safety by explicitly defining what is allowed

setlocal enabledelayedexpansion

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked by safe-bin: rm requires exactly one filename 1>&2
  exit /b 99
)

rem Check for any switches or flags (anything starting with / or -)
for %%A in (%*) do (
  set "arg=%%~A"
  echo !arg! | findstr /R "^[-/]" >nul && (
    echo Blocked by safe-bin: rm no flags allowed %* 1>&2
    exit /b 99
  )
)

rem Check for wildcards (not allowed in whitelist mode)
echo %* | findstr /R "[\*\?]" >nul && (
  echo Blocked by safe-bin: rm no wildcards allowed %* 1>&2
  exit /b 99
)

rem Count arguments - must be exactly one
set "count=0"
for %%A in (%*) do (
  set /a count+=1
  set "target=%%~fA"
)

rem Whitelist check: require exactly one argument
if %count% NEQ 1 (
  echo Blocked by safe-bin: rm accepts exactly one filename only %* 1>&2
  exit /b 99
)

rem Whitelist check: file must exist
if not exist "%target%" (
  echo Blocked by safe-bin: file not found: %target% 1>&2
  exit /b 99
)

rem Whitelist check: must be a file, not a directory
if exist "%target%\NUL" (
  echo Blocked by safe-bin: directories not allowed: %target% 1>&2
  exit /b 99
)

rem Whitelist approved: delete the single specified file
del "%target%"
