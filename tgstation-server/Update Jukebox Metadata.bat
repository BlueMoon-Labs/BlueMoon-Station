@echo off
setlocal EnableExtensions
title Jukebox Metadata Updater
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
cd /d "%~dp0"

REM Prefer the live server folder (config is a symlink to gamedata\config).
REM Fall back to the repo root when the batch is run outside tgstation-server.
set "WORKDIR="
if exist "gamefolder\config\jukebox_music\sounds" set "WORKDIR=gamefolder"
if not defined WORKDIR if exist "..\config\jukebox_music\sounds" set "WORKDIR=.."
if not defined WORKDIR set "WORKDIR=.."

pushd "%WORKDIR%"
echo Working directory: "%CD%"
echo.

REM No args = incremental update. You can also pass --check, --force, --jobs N.
if "%~1"=="" (
	if exist "tools\bootstrap\python.bat" (
		call "tools\bootstrap\python.bat" "tools\jukebox_metadata\analyzer.py" --update
	) else (
		python "tools\jukebox_metadata\analyzer.py" --update
	)
) else (
	if exist "tools\bootstrap\python.bat" (
		call "tools\bootstrap\python.bat" "tools\jukebox_metadata\analyzer.py" %*
	) else (
		python "tools\jukebox_metadata\analyzer.py" %*
	)
)
set "RESULT=%ERRORLEVEL%"
popd

echo.
if not "%RESULT%"=="0" (
	echo Metadata update failed with exit code %RESULT%.
	echo.
	echo Make sure Python and deps are available:
	echo   python -m pip install -r tools\jukebox_metadata\requirements.txt
	echo ffmpeg is optional but preferred; soundfile is the fallback decoder.
) else (
	echo Done.
)
pause
exit /b %RESULT%
