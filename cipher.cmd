@echo off
rem Safe wrapper for cipher command - blocks destructive disk wiping operations
rem
rem The /W parameter performs secure deletion by overwriting free disk space
rem with random data, which can be very time-consuming and potentially destructive
rem This wrapper allows normal cipher operations while blocking /W usage

rem Check if arguments contain the /W flag (case-insensitive, with spaces around it)
echo %* | findstr /I " /W " >nul && (echo Blocked: cipher %* 1>&2 & exit /b 99)

rem If /W flag not detected, pass all arguments through to real cipher command
cipher %*
