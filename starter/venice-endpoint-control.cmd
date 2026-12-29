@echo off
rem Windows twin of the Venice Agent Endpoint Control starter (venice-endpoint-control, beside this file): it runs
rem that POSIX starter under Git Bash, as the Claude Code plugin's hooks run under Git Bash. Git for Windows is a
rem prerequisite. Without it, a hook exits 2, which Cursor reads as a deny, and any other command exits 1; both say Git
rem for Windows is required.
rem The shared Venice folder is %USERPROFILE%\.venice\endpoint-control. HOME is the user profile too unless it is set.
rem It makes no network call, reads no secret and puts none on a command line. It has not been run on Windows yet.
setlocal EnableExtensions DisableDelayedExpansion
rem cmd looks for a command in the current folder before PATH; this turns that off for this script and what it starts.
set "NoDefaultCurrentDirectoryInExePath=1"
if not defined HOME set "HOME=%USERPROFILE%"
set "bash="
if exist "%ProgramFiles%\Git\bin\bash.exe" set "bash=%ProgramFiles%\Git\bin\bash.exe"
if not defined bash if exist "%LOCALAPPDATA%\Programs\Git\bin\bash.exe" set "bash=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"
if not defined bash goto :no_bash
"%bash%" "%~dp0venice-endpoint-control" %*
exit /b %errorlevel%

:no_bash
echo venice-endpoint-control: Git for Windows is required: no Git\bin\bash.exe in Program Files or in %LOCALAPPDATA%\Programs, and without it the Venice hooks cannot run. 1>&2
if /i "%~1"=="hook" exit /b 2
exit /b 1
