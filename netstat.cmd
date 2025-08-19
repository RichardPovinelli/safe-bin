@echo off
rem Safe wrapper for netstat command - blocks detailed network information disclosure
rem
rem This script blocks detailed netstat operations that can reveal:
rem - Active network connections and remote endpoints
rem - Listening ports and services
rem - Process IDs associated with network connections
rem - Routing table information
rem - Network interface statistics
rem - Protocol-specific connection details
rem
rem Only basic connection information without sensitive details is allowed
rem Detailed network information can be used for reconnaissance

rem Check arguments for sensitive information flags
echo %* | findstr /I " -a " >nul && (
  echo Blocked: netstat -a (all connections) not allowed %* 1>&2
  exit /b 99
)

echo %* | findstr /I " -n " >nul && (
  echo Blocked: netstat -n (numerical addresses) not allowed %* 1>&2
  exit /b 99
)

echo %* | findstr /I " -o " >nul && (
  echo Blocked: netstat -o (process IDs) not allowed %* 1>&2
  exit /b 99
)

echo %* | findstr /I " -p " >nul && (
  echo Blocked: netstat -p (protocol stats) not allowed %* 1>&2
  exit /b 99
)

echo %* | findstr /I " -r " >nul && (
  echo Blocked: netstat -r (routing table) not allowed %* 1>&2
  exit /b 99
)

echo %* | findstr /I " -s " >nul && (
  echo Blocked: netstat -s (statistics) not allowed %* 1>&2
  exit /b 99
)

rem If no arguments, show basic usage instead of full output
if "%~1"=="" (
  echo Basic network status: Use Windows Network settings for details
  exit /b 0
)

rem Block all other netstat operations
echo Blocked: netstat %* 1>&2
echo Network information blocked for security 1>&2
exit /b 99
