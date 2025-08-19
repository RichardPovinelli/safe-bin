@echo off
rem Safe wrapper for robocopy command - whitelist approach for safe directory copying
rem
rem This script uses a whitelist security model that ONLY allows:
rem - Basic directory copying with source and destination only
rem - Destination must be new (non-existent) or empty
rem - Only safe copying flags that don't modify or delete existing data
rem
rem Whitelisted flags for safe copying:
rem /S - Copy subdirectories (excluding empty ones)
rem /E - Copy subdirectories (including empty ones)
rem /R:n - Retry count for failed copies
rem /W:n - Wait time between retries
rem /V - Verbose output
rem /NP - No progress display
rem /LOG:file - Log to file
rem /TEE - Output to console and log file
rem
rem All other flags are blocked by default (whitelist security model)

setlocal enabledelayedexpansion

rem Whitelist check: Must have at least 2 arguments (source and destination)
if "%~2"=="" (
  echo Blocked by safe-bin: robocopy requires source and destination 1>&2
  exit /b 99
)

rem Check all arguments - only allow whitelisted flags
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
      if /I "!arg!"=="/NP" set "allowed=true"
      if /I "!arg!"=="/TEE" set "allowed=true"
      
      rem Allow retry and wait flags with parameters (R:n, W:n)
      echo !arg! | findstr /I "^/R:[0-9]*$" >nul && set "allowed=true"
      echo !arg! | findstr /I "^/W:[0-9]*$" >nul && set "allowed=true"
      
      rem Allow log file flag (LOG:filename)
      echo !arg! | findstr /I "^/LOG:" >nul && set "allowed=true"
      
      rem If flag is not whitelisted, block the operation
      if "!allowed!"=="false" (
        echo Blocked by safe-bin: robocopy flag not allowed: !arg! 1>&2
        echo Allowed flags: /S /E /V /NP /TEE /R:n /W:n /LOG:file 1>&2
        exit /b 99
      )
    )
  )
)

rem Extract source and destination from first two arguments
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

rem Whitelist approved: Execute safe robocopy operation
robocopy %*
