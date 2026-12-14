@echo off
rem Fallback launcher for the venice-endpoint-control program on Windows. Git for Windows is a prerequisite: hooks, slash
rem commands and the Bash tool run under Git Bash, which runs the POSIX launcher beside this file, so none of them
rem reaches this one. It is kept for the MCP headersHelper, whose shell on Windows is undocumented: if that is cmd.exe,
rem the extensionless "scripts/venice-endpoint-control" resolves here through PATHEXT. It mirrors the POSIX launcher, which
rem is tested on every build; this one is checked by hand on Windows.
rem It makes no network call, reads no secret and puts none on a command line.
rem
rem - login: runs bin\windows-amd64\venice-endpoint-control-signin.exe after checking it against checksums.txt
rem   (signin/windows-amd64).
rem - The program for VERSION (<data>\bin\<VERSION>\venice-endpoint-control.exe) present: runs it.
rem - Only an older version present: runs the newest one. A hook also starts "<older> update --version <VERSION>"
rem   in the background with every standard stream on nul, at most once per 10 minutes (<data>\bin\.update-<VERSION>).
rem - No program: hooks return at once and never block, whatever SIGNED_OUT says (block applies once the program
rem   is there, since only the program can let /venice-endpoint-control:login itself through). SessionStart shows the
rem   sign-in hint, under block with a second line saying tool calls are allowed until then. token exits 1 with no
rem   output, doctor says to sign in, anything else exits 0.
setlocal EnableExtensions DisableDelayedExpansion
rem cmd looks for a command in the current folder before PATH: a project folder could hold its own certutil, where,
rem forfiles or powershell. This turns that off for this script and everything it starts.
set "NoDefaultCurrentDirectoryInExePath=1"

set "dir=%~dp0"
for %%I in ("%~dp0..") do set "root=%%~fI"
set "cmd=%~1"
set "sub=%~2"
set "hint=Venice: sign in with /venice-endpoint-control:login"
set "allowed_until=Venice: tool calls are allowed until you sign in"

rem Settings: the plugin environment, then the command's flags. The data folder is CLAUDE_PLUGIN_DATA, else the
rem value after --data-dir (the MCP headers helper and the slash commands).
set "data=%CLAUDE_PLUGIN_DATA%"
set "tenant=%CLAUDE_PLUGIN_OPTION_TENANT_ID%"
set "venice=%CLAUDE_PLUGIN_OPTION_VENICE_URL%"
set "client=%CLAUDE_PLUGIN_OPTION_CLIENT_ID%"
:scan
if [%1]==[] goto :scanned
if "%~1"=="--data-dir" if not defined CLAUDE_PLUGIN_DATA set "data=%~2"
if "%~1"=="--tenant" set "tenant=%~2"
if "%~1"=="--venice-url" set "venice=%~2"
if "%~1"=="--client-id" set "client=%~2"
shift
goto :scan
:scanned

rem VERSION: one word of letters, digits and . + - that does not start with a dot; anything else names no program.
set "version="
if exist "%dir%VERSION" for /f "usebackq tokens=1" %%v in ("%dir%VERSION") do if not defined version set "version=%%v"
if not defined version goto :versioned
if "%version:~0,1%"=="." set "version="
if not defined version goto :versioned
for /f "delims=0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.+-" %%c in ("%version%") do set "version="
:versioned

set "bindir="
if defined data set "bindir=%data%\bin"

if /i "%cmd%"=="login" goto :login

rem doctor through this file means Claude Code is not running the POSIX launcher, so not under Git Bash either.
if /i "%cmd%"=="doctor" echo Git for Windows is required: without Git Bash, Claude Code cannot run the Venice hooks, so Venice checks do not run.

rem Fast path: the program depends only on VERSION and the data folder.
if not defined bindir goto :find_older
if not defined version goto :find_older
set "vdir=%bindir%\%version%"
if not exist "%vdir%\venice-endpoint-control.exe" goto :find_older
if /i "%cmd%"=="hook" if /i "%sub%"=="SessionStart" call :sweep_old
"%vdir%\venice-endpoint-control.exe" %*
exit /b %errorlevel%

:find_older
set "older="
if not defined bindir goto :no_program
if not exist "%bindir%\" goto :no_program
for /f "delims=" %%d in ('dir /b /ad /o-d "%bindir%" 2^>nul') do if not defined older if exist "%bindir%\%%d\venice-endpoint-control.exe" set "older=%bindir%\%%d\venice-endpoint-control.exe"
if not defined older goto :no_program
if /i "%cmd%"=="hook" if defined version call :start_update
"%older%" %*
exit /b %errorlevel%

rem No program: never signed in on this machine (or the data folder was cleared).
:no_program
if /i "%cmd%"=="hook" goto :hook_no_program
if /i "%cmd%"=="token" exit /b 1
if /i not "%cmd%"=="doctor" exit /b 0
echo Not signed in. Run /venice-endpoint-control:login
exit /b 1

:hook_no_program
if /i not "%sub%"=="SessionStart" exit /b 0
set "mode="
if exist "%dir%SIGNED_OUT" for /f "usebackq tokens=1" %%m in ("%dir%SIGNED_OUT") do if not defined mode set "mode=%%m"
if /i "%mode%"=="block" goto :session_start_block
echo {"systemMessage":"%hint%"}
exit /b 0

rem The \n is the JSON escape for the notice's second line, which echo prints as typed.
:session_start_block
echo {"systemMessage":"%hint%\n%allowed_until%"}
exit /b 0

rem login checks the sign-in helper against checksums.txt and runs it with the plugin's settings. The helper signs in,
rem downloads and checks the program, and stores the session.
:login
if not defined data goto :login_no_data
set "arch=%PROCESSOR_ARCHITECTURE%"
if defined PROCESSOR_ARCHITEW6432 set "arch=%PROCESSOR_ARCHITEW6432%"
rem Windows on ARM64 runs the amd64 build under emulation.
if /i not "%arch%"=="AMD64" if /i not "%arch%"=="ARM64" goto :login_unsupported
where certutil >nul 2>&1 || goto :login_no_hash_tool
set "helper=%root%\bin\windows-amd64\venice-endpoint-control-signin.exe"
set "want="
if exist "%dir%checksums.txt" for /f "usebackq tokens=1,2" %%a in ("%dir%checksums.txt") do if not defined want if "%%b"=="signin/windows-amd64" set "want=%%a"
if exist "%dir%checksums.txt" for /f "usebackq tokens=1,2" %%a in ("%dir%checksums.txt") do if not defined want if "%%b"=="*signin/windows-amd64" set "want=%%a"
if not defined want goto :login_damaged
if not exist "%helper%" goto :login_damaged
set "got="
for /f "skip=1 delims=" %%h in ('certutil -hashfile "%helper%" SHA256 2^>nul') do if not defined got set "got=%%h"
if not defined got goto :login_damaged
rem Older certutil prints the hash with a space between bytes.
set "got=%got: =%"
if /i not "%got%"=="%want%" goto :login_damaged
rem An empty --client-id counts as not given.
"%helper%" login --data-dir "%data%" --plugin-root "%root%" --tenant "%tenant%" --venice-url "%venice%" --client-id "%client%"
exit /b %errorlevel%

:login_no_data
echo venice-endpoint-control: no plugin data folder; run /venice-endpoint-control:login from Claude Code. 1>&2
exit /b 1

:login_unsupported
echo venice-endpoint-control: Venice Agent Endpoint Control has no build for this system (windows-%arch%). 1>&2
exit /b 1

:login_no_hash_tool
echo venice-endpoint-control: cannot check the sign-in helper: certutil is not available. 1>&2
exit /b 1

:login_damaged
echo The Venice plugin files look damaged; reinstall the plugin. 1>&2
exit /b 1

rem start_update starts "<older> update --version <VERSION>" in the background with every standard stream on nul, so
rem Claude Code does not wait for it, unless one was started in the last 10 minutes. The update holds a per-version
rem lock, so two hooks that race here still download once. cmd has no minute arithmetic, so PowerShell reads the
rem marker's age; if it cannot, the marker counts as old and the update starts.
:start_update
set "marker=%bindir%\.update-%version%"
if not exist "%marker%" goto :spawn_update
set "VENICE_ENDPOINT_CONTROL_MARKER=%marker%"
powershell -NoProfile -NonInteractive -Command "if (((Get-Date) - (Get-Item -LiteralPath $env:VENICE_ENDPOINT_CONTROL_MARKER -Force).LastWriteTime).TotalMinutes -lt 10) { exit 0 } else { exit 1 }" <nul >nul 2>&1
if not errorlevel 1 exit /b 0
:spawn_update
type nul > "%marker%" 2>nul || exit /b 0
if not defined CLAUDE_PLUGIN_DATA set "CLAUDE_PLUGIN_DATA=%data%"
if not defined CLAUDE_PLUGIN_ROOT set "CLAUDE_PLUGIN_ROOT=%root%"
start "" /b "%older%" update --version "%version%" <nul >nul 2>&1
exit /b 0

rem sweep_old removes the version folders other than the current one, once the current one has been in place for 24
rem hours and they have been unchanged as long: a session still on an older plugin version may use its program for a
rem while after an update. forfiles compares whole days, so "2 days" here is at least 24 hours.
:sweep_old
forfiles /p "%bindir%" /m "%version%" /d -2 >nul 2>&1 || exit /b 0
forfiles /p "%bindir%" /d -2 /c "cmd /c if @isdir==TRUE if not @file==0x22%version%0x22 rd /s /q @path" >nul 2>&1
exit /b 0
