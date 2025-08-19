@echo off
rem Safe wrapper for xcopy command - whitelist approach for safe directory copying
rem
rem This script uses a whitelist security model that ONLY allows:
rem - Directory copying to new or empty destinations
rem - Source must be an existing directory
rem - Destination must be new (non-existent) or empty
rem - Only safe flags that don't overwrite or modify existing data
rem
rem Whitelisted flags:
rem /S - Copy directories and subdirectories except empty ones
rem /E - Copy directories and subdirectories, including empty ones
rem /V - Verify each file as it is written
rem /Y - Suppress prompting (safe since we validate destination is empty)
rem
rem xcopy can recursively overwrite entire directory structures
rem This wrapper ensures only safe, additive copying operations

setlocal enabledelayedexpansion

rem Whitelist check: Must have at least 2 arguments (source and destination)
if "%~2"=="" (
  echo Blocked by safe-bin: xcopy requires source and destination 1>&2
  exit /b 99
)

rem Check all arguments for flags - only allow whitelisted ones
for %%A in (%*) do (
  set "arg=%%~A"
  
  rem Skip source and destination (first two arguments)
  if not "%%A"=="%~1" if not "%%A"=="%~2" (
    rem Check if this is a flag (starts with /)
    echo !arg! | findstr /R "^/" >nul && (
      set "allowed=false"
      
      rem Whitelist of safe copying flags
      if /I "!arg!"=="/S" set "allowed=true"
      if /I "!arg!"=="/E" set "allowed=true"
      if /I "!arg!"=="/V" set "allowed=true"
      if /I "!arg!"=="/Y" set "allowed=true"
      
      rem If flag is not whitelisted, block the operation
      if "!allowed!"=="false" (
        echo Blocked by safe-bin: xcopy flag not allowed: !arg! 1>&2
        echo Allowed flags: /S /E /V /Y 1>&2
        exit /b 99
      )
    )
  )
)

rem Extract source and destination
set "source=%~1"
set "destination=%~2"

rem Whitelist check: Source directory must exist
if not exist "%source%" (
  echo Blocked by safe-bin: source not found: %source% 1>&2
  exit /b 99
)

rem Whitelist check: Source must be a directory
if not exist "%source%\NUL" (
  echo Blocked by safe-bin: source must be a directory: %source% 1>&2
  exit /b 99
)

rem Whitelist check: If destination exists, it must be empty
if exist "%destination%" (
  if exist "%destination%\NUL" (
    rem Check if destination directory is empty
    dir /b "%destination%" 2>nul | findstr "." >nul && (
      echo Blocked by safe-bin: destination directory not empty: %destination% 1>&2
      exit /b 99
    )
  ) else (
    rem Destination exists but is not a directory
    echo Blocked by safe-bin: destination exists and is not a directory: %destination% 1>&2
    exit /b 99
  )
)

rem Whitelist approved: Execute safe xcopy operation
xcopy %*
