@echo off
rem Safe wrapper for netsh command - blocks dangerous network configuration changes
rem
rem This script blocks dangerous netsh operations that can:
rem - Disable Windows Firewall leaving system vulnerable
rem - Modify network interfaces and IP configurations
rem - Change routing tables affecting network connectivity
rem - Modify wireless profiles and security settings
rem - Change advanced network settings causing connectivity issues
rem - Reconfigure network protocols and services
rem
rem Only safe, read-only information commands are allowed
rem netsh modifications can break network connectivity and security

rem Check if no arguments provided
if "%~1"=="" (
  echo Blocked: netsh requires context %* 1>&2
  exit /b 99
)

rem Allow only safe, read-only netsh operations
if /I "%~1"=="interface" if /I "%~2"=="show" goto :allow
if /I "%~1"=="advfirewall" if /I "%~2"=="show" goto :allow
if /I "%~1"=="wlan" if /I "%~2"=="show" goto :allow
if /I "%~1"=="winhttp" if /I "%~2"=="show" goto :allow

rem Block all other netsh operations (set, add, delete, etc.)
echo Blocked: netsh %* 1>&2
echo Allowed: netsh [context] show commands (read-only operations) 1>&2
exit /b 99

:allow
netsh %*
