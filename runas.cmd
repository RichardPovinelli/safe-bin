@echo off
rem Safe wrapper for runas command - completely blocked for safety
rem
rem This script completely blocks all runas operations to prevent:
rem - Privilege escalation attempts
rem - Execution of commands under different user contexts
rem - Bypassing access controls and security restrictions
rem - Running potentially malicious commands with elevated privileges
rem - Lateral movement using other user accounts
rem - Credential harvesting and abuse
rem
rem runas can be used to execute commands with different privileges
rem All operations are blocked to prevent privilege escalation

echo Blocked: runas %* 1>&2
exit /b 99
