@echo off
rem Safe wrapper for mountvol command - blocks dangerous mount point operations
rem
rem The /P parameter permanently removes drive letter and folder mount points
rem The /D parameter removes drive letter assignment
rem These can make drives inaccessible and cause data loss if used incorrectly
rem This wrapper allows safe mountvol operations while blocking dangerous usage

rem Block any command containing the /P flag (remove mount points)
echo %* | findstr /I " /P " >nul && (echo Blocked: mountvol %* 1>&2 & exit /b 99)

rem Block any command containing the /D flag (remove drive letter)
echo %* | findstr /I " /D" >nul && (echo Blocked: mountvol %* 1>&2 & exit /b 99)

rem If /P flag not detected, pass all arguments through to real mountvol command
mountvol %*
