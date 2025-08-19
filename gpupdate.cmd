@echo off
rem Safe wrapper for gpupdate command - blocks group policy refresh operations
rem
rem This script blocks gpupdate operations that can:
rem - Force refresh of group policies potentially applying malicious settings
rem - Trigger immediate policy changes affecting system security
rem - Override local policy settings with domain policies
rem - Apply new restrictions or permissions immediately
rem - Cause system behavior changes through policy updates
rem - Potentially lock out users through policy enforcement
rem
rem Group policy updates can immediately change system security settings
rem All gpupdate operations are blocked to prevent policy manipulation

echo Blocked: gpupdate %* 1>&2
exit /b 99
