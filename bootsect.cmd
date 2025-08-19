@echo off
rem Safe wrapper for bootsect command - completely blocked for safety
rem
rem This script completely blocks all bootsect operations to prevent:
rem - Boot sector corruption making drives unbootable
rem - Overwriting master boot records (MBR)
rem - Installing incompatible boot loaders
rem - Damaging partition boot sectors
rem - Making system recovery difficult or impossible
rem - Creating unbootable system configurations
rem
rem bootsect modifies critical boot sector information
rem All operations are blocked to prevent boot system damage

echo Blocked: bootsect %* 1>&2
exit /b 99
