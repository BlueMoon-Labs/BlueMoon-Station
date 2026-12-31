@echo off
setlocal EnableExtensions DisableDelayedExpansion
if /i "%CBT_BUILD_MODE%"=="TGS" goto bootstrap
if "%TG_BOOTSTRAP_NODE_WINDOWS%"=="1" goto bootstrap

for %%N in (node.exe) do set "build_node=%%~$PATH:N"
if not defined build_node goto bootstrap
"%build_node%" -e "if (parseInt(process.versions.node, 10) < 26) process.exit(1); console.log('Using system-wide Node ' + process.version)"
if not "%errorlevel%"=="0" goto bootstrap
"%build_node%" "%~dp0build.js" %*
exit /b %errorlevel%

:bootstrap
"%~dp0..\bootstrap\node.bat" "%~dp0build.js" %*
