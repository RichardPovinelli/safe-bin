@echo off
rem Safe wrapper for arp command - allows read-only operations, blocks manipulation
rem
rem This script allows safe arp operations like:
rem - Viewing ARP table (-a flag)
rem - Displaying specific entries
rem
rem But blocks dangerous operations that can:
rem - Add malicious ARP entries for attacks
rem - Delete legitimate ARP entries causing connectivity issues
rem - Perform ARP poisoning preparation

rem Check for dangerous modification flags
echo %* | findstr /I " -d " >nul && (
  echo Blocked: arp -d (delete entries) not allowed %* 1>&2
  exit /b 99
)

echo %* | findstr /I " -s " >nul && (
  echo Blocked: arp -s (add entries) not allowed %* 1>&2
  exit /b 99
)

rem Allow read-only operations like -a (display all)
arp %*
