@echo off
rem Safe wrapper for copy command - whitelist approach for single file copying
rem
rem This script uses a whitelist security model that ONLY allows:
rem - Single file copying with explicit source and destination
rem - Source file must exist and not be a directory
rem - Destination must not exist (no overwriting)
rem - No wildcards or batch operations
rem
rem The copy command can overwrite files without warning and cause data loss
rem This wrapper ensures only safe, non-destructive copying operations

setlocal enabledelayedexpansion

rem Whitelist check: Must have exactly 2 arguments (source and destination)
if "%~2"=="" (
  echo Blocked by safe-bin: copy requires source and destination 1>&2
  exit /b 99
)

rem Count arguments - must be exactly two
set "count=0"
for %%A in (%*) do (
  set /a count+=1
)

rem Whitelist check: Require exactly two arguments
if %count% NEQ 2 (
  echo Blocked by safe-bin: copy accepts exactly two arguments only 1>&2
  exit /b 99
)

rem Check for wildcards in arguments
echo %* | findstr /R "[\*\?]" >nul && (
  echo Blocked by safe-bin: copy no wildcards allowed %* 1>&2
  exit /b 99
)

rem Extract source and destination
set "source=%~1"
set "destination=%~2"

rem Whitelist check: Source file must exist
if not exist "%source%" (
  echo Blocked by safe-bin: source file not found: %source% 1>&2
  exit /b 99
)

rem Whitelist check: Source must be a file, not a directory
if exist "%source%\NUL" (
  echo Blocked by safe-bin: source must be a file, not directory: %source% 1>&2
  exit /b 99
)

rem Whitelist check: Destination must not exist (no overwriting)
if exist "%destination%" (
  echo Blocked by safe-bin: destination already exists (no overwriting): %destination% 1>&2
  exit /b 99
)

rem Whitelist approved: Copy the single file to new destination
copy "%source%" "%destination%"
