@echo off
rem Safe wrapper for bcdboot command - completely blocked for safety
rem
rem This script completely blocks all bcdboot operations to prevent:
rem - Boot configuration corruption making system unbootable
rem - Overwriting existing boot records and configurations
rem - Creating invalid boot entries causing boot failures
rem - Modifying system partition boot files
rem - Potential system recovery complications
rem - Boot loader configuration damage
rem
rem bcdboot modifies critical boot configuration files
rem All operations are blocked to prevent boot system damage

echo Blocked: bcdboot %* 1>&2
exit /b 99
