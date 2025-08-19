@echo off
rem Safe wrapper for replace command - completely blocked for safety
rem
rem This script completely blocks all replace operations to prevent:
rem - Overwriting critical system files with potentially harmful versions
rem - Replacing executables that could compromise system security
rem - Batch file replacement operations causing widespread damage
rem - Updating system files without proper validation
rem - Potential corruption from incompatible file versions
rem
rem The replace command can overwrite system files and executables
rem All operations are blocked to maintain system integrity

echo Blocked: replace %* 1>&2
exit /b 99
