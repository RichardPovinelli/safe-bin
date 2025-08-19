@echo off
rem Safe wrapper for move command - whitelist approach for single file moving
rem
rem This script uses a whitelist security model that ONLY allows:
rem - Single file moving with explicit source and destination
rem - Source file must exist and not be a directory
rem - Destination must not exist (no overwriting)
rem - No wildcards or batch operations
rem
rem The move command can overwrite files and permanently relocate data
rem This wrapper ensures only safe, non-destructive moving operations

setlocal enabledelayedexpansion

rem Whitelist check: Must have exactly 2 arguments (source and destination)
if "%~2"=="" (
  echo Blocked by safe-bin: move requires source and destination 1>&2
  exit /b 99
)

rem Count arguments - must be exactly two
set "count=0"
for %%A in (%*) do (
  set /a count+=1
)

rem Whitelist check: Require exactly two arguments
if %count% NEQ 2 (
  echo Blocked by safe-bin: move accepts exactly two arguments only 1>&2
  exit /b 99
)

rem Check for wildcards in arguments
echo %* | findstr /R "[\*\?]" >nul && (
  echo Blocked by safe-bin: move no wildcards allowed %* 1>&2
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

rem Whitelist approved: Move the single file to new destination
move "%source%" "%destination%"
