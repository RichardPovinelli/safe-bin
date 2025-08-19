@echo off
rem Safe wrapper for route command - blocks dangerous routing table modifications
rem
rem This script blocks dangerous route operations that can:
rem - Modify network routing tables disrupting connectivity
rem - Add malicious routes redirecting network traffic
rem - Delete critical routes breaking network access
rem - Change default gateways affecting internet access
rem - Redirect traffic through attacker-controlled systems
rem
rem Only safe, read-only routing information display is allowed
rem Routing modifications can break network connectivity

rem Check if no arguments provided - this shows current routes (allowed)
if "%~1"=="" goto :allow

rem Allow only read-only route operations
if /I "%~1"=="print" goto :allow

rem Block all other route operations (add, delete, change)
echo Blocked: route %* 1>&2
echo Allowed: route (display), route print (display routing table) 1>&2
exit /b 99

:allow
route %*
