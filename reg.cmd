@echo off
rem Safe wrapper for reg command - whitelist approach allowing only safe read operations
rem
rem This script uses a whitelist approach to only allow safe registry operations.
rem All registry modification operations are blocked by default unless explicitly
rem permitted. This provides maximum security by denying everything except known
rem safe read-only operations.
rem
rem Allowed operations:
rem - reg query: Read registry values and keys
rem - reg flags: Display registry flags (read-only operation)
rem
rem All other operations (add, delete, import, export, etc.) are blocked

rem Check if first argument is empty
if "%~1"=="" (echo Blocked: reg with no operation specified %* 1>&2 & exit /b 99)

rem Whitelist: Allow only safe read operations
if /I "%~1"=="query" goto :allow
if /I "%~1"=="flags" goto :allow

rem Block all other operations (blacklist everything not whitelisted)
echo Blocked: reg %* 1>&2
exit /b 99

rem Allow whitelisted operations to proceed
:allow
reg %*
