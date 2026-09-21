@echo off
setlocal enabledelayedexpansion
rem Project-local hvigor wrapper (the flutter tool prefers ohos/hvigorw.bat over
rem the DevEco Studio one). Launch hvigor via node directly; DevEco tools are
rem prepended to PATH so the inner ohpm / flutter-assemble calls resolve.
rem Adjust IDE_ROOT (or set TRIPWISE_DEVECO_HOME) if DevEco Studio moves.
if defined TRIPWISE_DEVECO_HOME (set "IDE_ROOT=%TRIPWISE_DEVECO_HOME%") else set "IDE_ROOT=D:ProgramFilesHuaweiDevEco Studio"
set "NODE_EXE=!IDE_ROOT!	ools
ode
ode.exe"
set "HVIGORW_JS=!IDE_ROOT!	oolshvigorinhvigorw.js"
set "PATH=!IDE_ROOT!	oolsohpmin;!IDE_ROOT!	ools
ode;!IDE_ROOT!	oolshvigorin;!PATH!"
"!NODE_EXE!" "!HVIGORW_JS!" %*
exit /b %ERRORLEVEL%