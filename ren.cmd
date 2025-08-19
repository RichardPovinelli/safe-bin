@echo off
rem Safe wrapper for ren command - alias for rename command
rem
rem This script redirects to the safe rename wrapper to ensure
rem consistent protection regardless of which command name is used
rem
rem Both 'ren' and 'rename' perform the same file renaming operations
rem and pose the same risks of overwriting or renaming critical files

rem Redirect to the safe rename wrapper with all arguments
call "%~dp0rename.cmd" %*
