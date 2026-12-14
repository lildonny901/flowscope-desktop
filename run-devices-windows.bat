@echo off
rem FlowScope Connected Devices for Windows: installs for the current user on first run, then opens Connected Devices in its own window.
setlocal
set "APPDIR=%LOCALAPPDATA%\FlowScope-Desktop"
if exist "%APPDIR%\venv\Scripts\pythonw.exe" if exist "%APPDIR%\app\flowscope_desktop\devices_app.py" goto start
echo First run: installing FlowScope Desktop for %USERNAME% (no administrator rights needed)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-FlowScope.ps1"
if errorlevel 1 (
  echo.
  echo Install failed. See the message above.
  pause
  exit /b 1
)
:start
pushd "%APPDIR%\app"
start "" "%APPDIR%\venv\Scripts\pythonw.exe" -m flowscope_desktop --devices %*
popd
endlocal
