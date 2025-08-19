@echo off
rem Safe wrapper for fdisk command - completely blocked for safety
rem
rem This script completely blocks all fdisk operations to prevent:
rem - Accidental partition deletion causing massive data loss
rem - MBR/partition table corruption that makes drives unbootable
rem - Disk repartitioning that destroys existing file systems
rem - Any disk-level operations that could affect system stability
rem
rem fdisk is an extremely dangerous command that can make entire drives
rem inaccessible and cause permanent data loss. All operations are blocked.

echo Blocked: fdisk %* 1>&2
exit /b 99
