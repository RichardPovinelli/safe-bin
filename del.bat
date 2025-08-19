@echo off
rem Safe wrapper for del command - prevents accidental mass file deletion
rem
rem This script blocks two major categories of dangerous del operations:
rem 1. Wildcard usage (*, ?) that could delete unintended files
rem 2. Running del with no arguments which could prompt for dangerous operations

rem Block any command containing wildcards (* or ?) using regex pattern matching
echo %* | findstr /R "[\*\?]" >nul && (echo Blocked: del %* 1>&2 & exit /b 99)

rem Block del command with no arguments to prevent accidental prompts
if "%~1"=="" (echo Blocked: del with no args 1>&2 & exit /b 99)

rem If all safety checks pass, execute the real del command with original arguments
del %*
