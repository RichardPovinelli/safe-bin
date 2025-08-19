@echo off
rem Safe wrapper for rename/ren command - whitelist approach for single file renaming
rem
rem This script uses a whitelist security model that ONLY allows:
rem - Single file renaming with explicit old and new names
rem - Source file must exist and not be a directory
rem - New name must not conflict with existing files
rem - No wildcards or batch operations
rem
rem The rename command can rename critical system files or overwrite files
rem This wrapper ensures only safe, single file renaming operations

setlocal enabledelayedexpansion

rem Whitelist check: Must have exactly 2 arguments (old name and new name)
if "%~2"=="" (
  echo Blocked by safe-bin: rename requires old and new filename 1>&2
  exit /b 99
)

rem Count arguments - must be exactly two
set "count=0"
for %%A in (%*) do (
  set /a count+=1
)

rem Whitelist check: Require exactly two arguments
if %count% NEQ 2 (
  echo Blocked by safe-bin: rename accepts exactly two arguments only 1>&2
  exit /b 99
)

rem Check for wildcards in arguments
echo %* | findstr /R "[\*\?]" >nul && (
  echo Blocked by safe-bin: rename no wildcards allowed %* 1>&2
  exit /b 99
)

rem Extract old and new names
set "oldname=%~1"
set "newname=%~2"

rem Whitelist check: Source file must exist
if not exist "%oldname%" (
  echo Blocked by safe-bin: source file not found: %oldname% 1>&2
  exit /b 99
)

rem Whitelist check: Source must be a file, not a directory
if exist "%oldname%\NUL" (
  echo Blocked by safe-bin: cannot rename directories: %oldname% 1>&2
  exit /b 99
)

rem Whitelist check: New name must not exist (no overwriting)
if exist "%newname%" (
  echo Blocked by safe-bin: target name already exists: %newname% 1>&2
  exit /b 99
)

rem Whitelist approved: Rename the single file
rename "%oldname%" "%newname%"
