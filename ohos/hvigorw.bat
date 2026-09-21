@echo off
setlocal
rem Project-local hvigor wrapper (the flutter tool prefers ohos/hvigorw.bat over
rem the DevEco Studio one). Launch hvigor via node directly; DevEco tools are
rem prepended to PATH so the inner ohpm / flutter-assemble calls resolve.
rem Adjust IDE_ROOT (or set TRIPWISE_DEVECO_HOME) if DevEco Studio moves.
if defined TRIPWISE_DEVECO_HOME (
  set "IDE_ROOT=%TRIPWISE_DEVECO_HOME%"
) else (
  set "IDE_ROOT=D:\ProgramFiles\Huawei\DevEco Studio"
)
set "NODE_EXE=%IDE_ROOT%\tools\node\node.exe"
set "HVIGORW_JS=%IDE_ROOT%\tools\hvigor\bin\hvigorw.js"
set "PATH=%IDE_ROOT%\tools\ohpm\bin;%IDE_ROOT%\tools\node;%IDE_ROOT%\tools\hvigor\bin;%PATH%"
"%NODE_EXE%" "%HVIGORW_JS%" %*
exit /b %ERRORLEVEL%
