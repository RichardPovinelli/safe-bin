@echo off
rem Safe wrapper for convert command - completely blocked for safety
rem
rem This script completely blocks all convert operations to prevent:
rem - Converting file systems (FAT to NTFS) which is irreversible
rem - Potential data loss during conversion process
rem - File system corruption if conversion fails or is interrupted
rem - Loss of file system specific features and metadata
rem - System becoming unbootable if boot drive conversion fails
rem
rem File system conversion is a high-risk operation that can cause
rem permanent data loss. All operations are blocked for safety.

echo Blocked: convert %* 1>&2
exit /b 99
