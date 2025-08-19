@echo off
rem Safe wrapper for git command - protects against destructive Git operations
rem
rem This script provides comprehensive protection against common Git commands that
rem can cause data loss, repository corruption, or collaboration issues while
rem preserving all safe Git functionality for normal development work.

setlocal
rem Add spaces around arguments for easier pattern matching in security checks
set "ARGS= %* "

rem Find the real git.exe location to bypass this wrapper when executing safe commands
rem Skip any results from safe-bin directory to avoid recursion
for /f "usebackq delims=" %%G in (`where git.exe 2^>nul`) do (
  echo %%G | findstr /I "safe-bin" >nul || (if not defined REAL_GIT set "REAL_GIT=%%G")
)

rem Block destructive reset operations that permanently destroy uncommitted changes
echo %ARGS% | findstr /I " reset --hard " >nul && goto :block

rem Block aggressive cleaning that force-deletes all untracked files and directories
echo %ARGS% | findstr /I " clean -fdx " >nul && goto :block

rem Block force push operations that can rewrite shared repository history
if /I "%~1"=="push" (
  echo %ARGS% | findstr /I " --force " >nul && goto :block
  echo %ARGS% | findstr /I " -f " >nul && goto :block
)

rem Block force branch deletion that can cause permanent loss of branch work
if /I "%~1"=="branch" if /I "%~2"=="-D" goto :block

rem Block forced checkout/switch operations that discard local changes
if /I "%~1"=="checkout" (echo %ARGS% | findstr /I " -f " >nul && goto :block)
if /I "%~1"=="switch" (echo %ARGS% | findstr /I " -f " >nul && goto :block)

rem Block git-filter-repo completely (powerful history rewriting tool)
if /I "%~1"=="filter-repo" goto :block

rem Block dangerous stash operations that can cause loss of stashed work
if /I "%~1"=="stash" (
  rem Block dropping all stashes at once
  if /I "%~2"=="drop" (echo %ARGS% | findstr /I " --all " >nul && goto :block)
  rem Block clearing all stashes
  if /I "%~2"=="clear" goto :block
)

rem Block forced worktree removal
if /I "%~1"=="worktree" if /I "%~2"=="remove" (echo %ARGS% | findstr /I " --force " >nul && goto :block)

rem Block mass forced submodule deinitialization
if /I "%~1"=="submodule" if /I "%~2"=="deinit" (
  echo %ARGS% | findstr /I " --force " >nul && (
    echo %ARGS% | findstr /I " --all " >nul && goto :block
  )
)

rem If all security checks pass, execute real git with original arguments
"%REAL_GIT%" %*
exit /b %ERRORLEVEL%

rem Block execution: output error message and exit with code 99
:block
echo Blocked: git %* 1>&2
exit /b 99
