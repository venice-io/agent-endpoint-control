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
rem - Only an older version present: runs the newest one. token (the MCP headersHelper, the one command that reaches
rem   this file; it reads venice_url from CLAUDE_CODE_MCP_SERVER_URL) and a hook also start the checked sign-in helper's
rem   install of the program for VERSION ("<helper> install", as the POSIX launcher does) in the background with every standard
rem   stream on nul, at most once per 10 minutes (<data>\bin\.update-<VERSION>), and only while venice_url passes
rem   check_venice; if the helper fails its check, "<older> update --version <VERSION>" instead. Unlike the POSIX
rem   launcher, this one never waits for an install and does not map --debug-log to --monitoring for a program from
rem   before 0.2.2: hooks, doctor and the slash commands never reach it, and the MCP headersHelper passes neither.
rem - No program: hooks return at once and never block, whatever SIGNED_OUT says (block applies once the program
rem   is there, since only the program can let /venice-endpoint-control:login itself through). SessionStart shows the
rem   sign-in hint, under block with a second line saying tool calls are allowed until then. token exits 1 with no
rem   output, doctor says to sign in, anything else exits 0.
rem - No program, and venice_url not set (only spaces, or an unsubstituted ${...}, counts as not set; unlike the POSIX
rem   launcher, a tab does not count as blank) or, as far as cmd can tell, not of the form
rem   <origin>/identity-gateway/<tenant>: SessionStart says instead that the plugin is not configured, says which of
rem   the two and to contact the administrator. Signing in cannot fix that, so it is the whole notice, with no second
rem   line under block; doctor prints the same text. This check is coarser than the POSIX launcher's; the program checks
rem   the whole value.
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
rem The not-configured notice is not_configured_head, what is wrong with venice_url, then not_configured_tail.
set "not_configured_head=Venice Agent Endpoint Control is not configured on this device ("
set "not_configured_tail=), so your organization's rules are not applied. Contact your administrator."

rem Settings: the plugin environment, then the command's flags. The data folder is CLAUDE_PLUGIN_DATA, else the
rem value after --data-dir (the MCP headers helper and the slash commands). venice_url is the Venice gateway URL with
rem the tenant, <origin>/identity-gateway/<tenant>. It is copied through FOR, which expands no character in it, and
rem expanded only once check_unsafe has found no character cmd treats as special in it.
set "data=%CLAUDE_PLUGIN_DATA%"
set "venice="
for /f "tokens=1* delims==" %%a in ('set CLAUDE_PLUGIN_OPTION_VENICE_URL 2^>nul') do if /i "%%a"=="CLAUDE_PLUGIN_OPTION_VENICE_URL" set "venice=%%b"
rem token (the MCP headersHelper) gets no plugin option: Claude Code sets CLAUDE_CODE_MCP_SERVER_URL to the server url,
rem venice_url as written, which the program's token reads too.
if not defined venice if /i "%~1"=="token" for /f "tokens=1* delims==" %%a in ('set CLAUDE_CODE_MCP_SERVER_URL 2^>nul') do if /i "%%a"=="CLAUDE_CODE_MCP_SERVER_URL" set "venice=%%b"
:scan
if [%1]==[] goto :scanned
if "%~1"=="--data-dir" if not defined CLAUDE_PLUGIN_DATA set "data=%~2"
if "%~1"=="--venice-url" set "venice=%~2"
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
if /i "%cmd%"=="token" if defined version call :start_update
"%older%" %*
exit /b %errorlevel%

rem No program: never signed in on this machine (or the data folder was cleared).
:no_program
if /i "%cmd%"=="hook" goto :hook_no_program
if /i "%cmd%"=="token" exit /b 1
if /i not "%cmd%"=="doctor" exit /b 0
call :check_venice
if defined missing goto :doctor_not_configured
echo Not signed in. Run /venice-endpoint-control:login
exit /b 1

rem What is wrong with venice_url may hold < and >, so FOR passes it to echo, which then does not read them as redirects.
:doctor_not_configured
for /f "delims=" %%m in ("%missing%") do echo %not_configured_head%%%m%not_configured_tail%
exit /b 1

:hook_no_program
if /i not "%sub%"=="SessionStart" exit /b 0
call :check_venice
if defined missing goto :session_start_not_configured
set "mode="
if exist "%dir%SIGNED_OUT" for /f "usebackq tokens=1" %%m in ("%dir%SIGNED_OUT") do if not defined mode set "mode=%%m"
if /i "%mode%"=="block" goto :session_start_block
echo {"systemMessage":"%hint%"}
exit /b 0

:session_start_not_configured
echo {"systemMessage":"%not_configured_head%%missing%%not_configured_tail%"}
exit /b 0

rem The \n is the JSON escape for the notice's second line, which echo prints as typed.
:session_start_block
echo {"systemMessage":"%hint%\n%allowed_until%"}
exit /b 0

rem login checks the sign-in helper against checksums.txt and runs it with the plugin's settings. The helper signs in,
rem downloads and checks the program, and stores the session.
:login
if not defined data goto :login_no_data
call :check_helper
if "%helper_err%"=="unsupported" goto :login_unsupported
if "%helper_err%"=="no_hash_tool" goto :login_no_hash_tool
if not defined helper_ok goto :login_damaged
call :check_unsafe
if defined unsafe goto :login_unsafe
"%helper%" login --data-dir "%data%" --plugin-root "%root%" --venice-url "%venice%"
exit /b %errorlevel%

:login_unsafe
echo venice-endpoint-control: venice_url is not valid: it must be ^<origin^>/identity-gateway/^<tenant-id^>. 1>&2
exit /b 1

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

rem check_helper sets helper to the sign-in helper (bin\windows-amd64\venice-endpoint-control-signin.exe) and helper_ok
rem to 1 once its SHA-256 matches its signin/windows-amd64 line in checksums.txt. Otherwise helper_ok is empty and
rem helper_err says why: unsupported (not an AMD64 or ARM64 Windows), no_hash_tool (no certutil) or damaged.
:check_helper
set "helper_ok="
set "helper_err=unsupported"
set "arch=%PROCESSOR_ARCHITECTURE%"
if defined PROCESSOR_ARCHITEW6432 set "arch=%PROCESSOR_ARCHITEW6432%"
rem Windows on ARM64 runs the amd64 build under emulation.
if /i not "%arch%"=="AMD64" if /i not "%arch%"=="ARM64" exit /b 0
set "helper_err=no_hash_tool"
where certutil >nul 2>&1 || exit /b 0
set "helper_err=damaged"
set "helper=%root%\bin\windows-amd64\venice-endpoint-control-signin.exe"
set "want="
if exist "%dir%checksums.txt" for /f "usebackq tokens=1,2" %%a in ("%dir%checksums.txt") do if not defined want if "%%b"=="signin/windows-amd64" set "want=%%a"
if exist "%dir%checksums.txt" for /f "usebackq tokens=1,2" %%a in ("%dir%checksums.txt") do if not defined want if "%%b"=="*signin/windows-amd64" set "want=%%a"
if not defined want exit /b 0
if not exist "%helper%" exit /b 0
set "got="
for /f "skip=1 delims=" %%h in ('certutil -hashfile "%helper%" SHA256 2^>nul') do if not defined got set "got=%%h"
if not defined got exit /b 0
rem Older certutil prints the hash with a space between bytes.
set "got=%got: =%"
if /i not "%got%"=="%want%" exit /b 0
set "helper_err="
set "helper_ok=1"
exit /b 0

rem start_update starts the install of the program for VERSION in the background with every standard stream on nul, so
rem Claude Code does not wait for it, unless one was started in the last 10 minutes or venice_url does not pass
rem check_venice: the checked sign-in helper's install (check_helper), or "<older> update --version <VERSION>" when the
rem helper fails its check. Both hold a per-version lock, so two hooks that race here still download once. cmd has no
rem minute arithmetic, so PowerShell reads the marker's age; if it cannot, or the marker is dated in the future, the
rem marker counts as old and the install starts.
:start_update
set "marker=%bindir%\.update-%version%"
if not exist "%marker%" goto :spawn_update
set "VENICE_ENDPOINT_CONTROL_MARKER=%marker%"
powershell -NoProfile -NonInteractive -Command "$ErrorActionPreference = 'Stop'; $age = ((Get-Date) - (Get-Item -LiteralPath $env:VENICE_ENDPOINT_CONTROL_MARKER -Force).LastWriteTime).TotalMinutes; if ($age -ge 0 -and $age -lt 10) { exit 0 } else { exit 1 }" <nul >nul 2>&1
if not errorlevel 1 exit /b 0
:spawn_update
call :check_venice
if defined missing exit /b 0
type nul > "%marker%" 2>nul || exit /b 0
call :check_helper
rem A helper that fails its checksum is recorded in the install's error file, which doctor shows (untested on Windows).
if "%helper_err%"=="damaged" (echo The sign-in helper failed its checksum; reinstall the venice-endpoint-control plugin)> "%bindir%\.update-%version%.err" 2>nul
if defined helper_ok start "" /b "%helper%" install --data-dir "%data%" --plugin-root "%root%" --venice-url "%venice%" <nul >nul 2>&1
if defined helper_ok exit /b 0
if not defined CLAUDE_PLUGIN_DATA set "CLAUDE_PLUGIN_DATA=%data%"
if not defined CLAUDE_PLUGIN_ROOT set "CLAUDE_PLUGIN_ROOT=%root%"
start "" /b "%older%" update --version "%version%" <nul >nul 2>&1
exit /b 0

rem sweep_old removes the version folders other than the current one, once the current program has been in place for 24
rem hours and they have been unchanged as long: a session still on an older plugin version may use its program for a
rem while after an update. The current one's age is its program file's: a running program touches its folder hourly.
rem forfiles compares whole days, so "2 days" here is at least 24 hours.
:sweep_old
forfiles /p "%vdir%" /m "venice-endpoint-control.exe" /d -2 >nul 2>&1 || exit /b 0
forfiles /p "%bindir%" /d -2 /c "cmd /c if @isdir==TRUE if not @file==0x22%version%0x22 rd /s /q @path" >nul 2>&1
exit /b 0

rem check_venice sets missing to what is wrong with venice_url, as the not-configured notice names it, and clears it
rem when the value passes this coarse check: https, or http for localhost or 127.0.0.1, a /identity-gateway/ path,
rem no trailing slash, no space, credentials, query or fragment, and no character cmd treats as special
rem (check_unsafe). A value of only spaces, or one left as an unsubstituted ${...} placeholder, is not set, as the
rem program reads it. The sign-in helper and the program check the whole value, as the POSIX launcher does.
:check_venice
set "missing=venice_url is not set"
if not defined venice exit /b 0
call :check_unsafe
if defined unsafe goto :venice_not_valid
if "%venice:~0,2%"=="${" exit /b 0
set "blank=%venice: =%"
if not defined blank exit /b 0
if not "%blank%"=="%venice%" goto :venice_not_valid
set "scheme_ok="
if /i "%venice:~0,6%"=="https:" if "%venice:~6,2%"=="//" set "scheme_ok=1"
if /i "%venice:~0,5%"=="http:" if "%venice:~5,12%"=="//localhost:" set "scheme_ok=1"
if /i "%venice:~0,5%"=="http:" if "%venice:~5,12%"=="//localhost/" set "scheme_ok=1"
if /i "%venice:~0,5%"=="http:" if "%venice:~5,12%"=="//127.0.0.1:" set "scheme_ok=1"
if /i "%venice:~0,5%"=="http:" if "%venice:~5,12%"=="//127.0.0.1/" set "scheme_ok=1"
if not defined scheme_ok goto :venice_not_valid
if "%venice:/identity-gateway/=%"=="%venice%" goto :venice_not_valid
if "%venice:~-1%"=="/" goto :venice_not_valid
if not "%venice:@=%"=="%venice%" goto :venice_not_valid
if not "%venice:?=%"=="%venice%" goto :venice_not_valid
if not "%venice:#=%"=="%venice%" goto :venice_not_valid
set "missing="
exit /b 0
:venice_not_valid
set "missing=venice_url is not valid: it must be <origin>/identity-gateway/<tenant-id>"
exit /b 0

rem check_unsafe sets unsafe when venice holds a character that could break this script once it is expanded: a double
rem quote, ampersand, pipe, angle bracket, caret, percent sign or exclamation mark. set prints the value and findstr
rem reads it, so nothing here expands it.
:check_unsafe
set "unsafe="
if not defined venice exit /b 0
set venice 2>nul | findstr /b /i /c:"venice=" | >nul findstr /r /c:"[&|<>^%%\"!]"
if not errorlevel 1 set "unsafe=1"
exit /b 0
