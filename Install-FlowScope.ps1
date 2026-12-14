<#
  FlowScope Desktop installer for Windows 10/11 (current user only, no administrator rights).
    powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1            install or update
    powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Run       install, then start
    powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Devices   install, then start Connected Devices
    add -Desktop to also put both shortcuts on the desktop
    powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Uninstall remove (add -Purge to remove settings)
  Needs Python 3.9+ from python.org or the Microsoft Store (the "py" launcher or "python" on PATH).
#>
param([switch]$Run, [switch]$Uninstall, [switch]$Purge, [switch]$Desktop, [switch]$Devices)
$ErrorActionPreference = "Stop"
$Src      = Split-Path -Parent $MyInvocation.MyCommand.Path
$AppDir   = Join-Path $env:LOCALAPPDATA "FlowScope-Desktop"
$Venv     = Join-Path $AppDir "venv"
$StartDir = Join-Path ([Environment]::GetFolderPath("Programs")) "FlowScope"
$Lnk      = Join-Path $StartDir "FlowScope Desktop.lnk"
$DeskLnk  = Join-Path ([Environment]::GetFolderPath("Desktop")) "FlowScope Desktop.lnk"
$DevLnk   = Join-Path $StartDir "FlowScope Connected Devices.lnk"
$DevDesk  = Join-Path ([Environment]::GetFolderPath("Desktop")) "FlowScope Connected Devices.lnk"
$Conf     = Join-Path $env:APPDATA "FlowScope-Desktop"

function Say($m)  { Write-Host "==> $m" -ForegroundColor Green }
function Warn($m) { Write-Host "[!] $m" -ForegroundColor Yellow }

if ($Uninstall) {
  Say "Removing FlowScope Desktop"
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $AppDir, $StartDir, $DeskLnk, $DevDesk
  if ($Purge) { Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $Conf; Say "Settings removed" }
  else { Write-Host "Settings kept in $Conf (use -Uninstall -Purge to remove)." }
  Say "Done."
  exit 0
}

if (-not (Test-Path (Join-Path $Src "flowscope_desktop"))) { throw "Run this from the unzipped FlowScope-Desktop folder." }

# Find Python 3.9+
$Py = $null; $PyArgs = @()
if (Get-Command py -ErrorAction SilentlyContinue) { $Py = "py"; $PyArgs = @("-3") }
elseif (Get-Command python -ErrorAction SilentlyContinue) { $Py = "python" }
if (-not $Py) { throw "Python 3 was not found. Install it from https://www.python.org/downloads/ (tick 'Add python.exe to PATH'), then run this again." }
& $Py @PyArgs -c "import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)"
if ($LASTEXITCODE -ne 0) { throw "Python 3.9 or newer is needed." }
Say ("Using " + (& $Py @PyArgs --version))

New-Item -ItemType Directory -Force -Path $AppDir | Out-Null
if (-not (Test-Path (Join-Path $Venv "Scripts\python.exe"))) {
  Say "Creating virtual environment in $Venv"
  & $Py @PyArgs -m venv $Venv
  if ($LASTEXITCODE -ne 0) { throw "Could not create the virtual environment." }
}
$VPy  = Join-Path $Venv "Scripts\python.exe"
$VPyw = Join-Path $Venv "Scripts\pythonw.exe"
Say "Installing PySide6 (Qt), pyqtgraph and psutil (first run downloads about 100 MB)"
& $VPy -m pip install --disable-pip-version-check -q --upgrade pip
& $VPy -m pip install --disable-pip-version-check -q --upgrade -r (Join-Path $Src "requirements.txt")
if ($LASTEXITCODE -ne 0) { throw "pip install failed. Check your internet connection and run this again." }

Say "Copying the app to $AppDir\app"
$New = Join-Path $AppDir "app.new"
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $New
New-Item -ItemType Directory -Force -Path $New | Out-Null
Copy-Item -Recurse -Force (Join-Path $Src "flowscope_desktop") $New
Get-ChildItem -Path $New -Recurse -Directory -Filter "__pycache__" | Remove-Item -Recurse -Force
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $AppDir "app")
Rename-Item $New "app"
Copy-Item -Force -ErrorAction SilentlyContinue (Join-Path $Src "README.txt") $AppDir

# Start Menu shortcut (pythonw = no console window). The working folder puts the app on the import path.
$Icon = Join-Path $AppDir "app\flowscope_desktop\assets\flowscope-desktop.ico"
function New-Shortcut($Path, $ArgsLine, $Desc = "FlowScope Desktop network analyzer") {
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Path) | Out-Null
  $sh = New-Object -ComObject WScript.Shell
  $s = $sh.CreateShortcut($Path)
  $s.TargetPath = $VPyw
  $s.Arguments = $ArgsLine
  $s.WorkingDirectory = (Join-Path $AppDir "app")
  $s.IconLocation = $Icon
  $s.Description = $Desc
  $s.Save()
}
New-Shortcut $Lnk "-m flowscope_desktop"
New-Shortcut $DevLnk "-m flowscope_desktop --devices" "FlowScope Connected Devices: every device this PC is connected to or can see"
if ($Desktop) {
  New-Shortcut $DeskLnk "-m flowscope_desktop"
  New-Shortcut $DevDesk "-m flowscope_desktop --devices" "FlowScope Connected Devices: every device this PC is connected to or can see"
}

Push-Location (Join-Path $AppDir "app")
$ver = & $VPy -m flowscope_desktop --version
Pop-Location
Say "Installed: $ver"
Say "Start it from the Start Menu (FlowScope > FlowScope Desktop) or run-windows.bat."
Say "Connected Devices on its own: Start Menu > FlowScope > FlowScope Connected Devices, or run-devices-windows.bat."
Write-Host "Default server: https://your-server.your-tailnet.ts.net:8451 (change it in Settings). This PC must be on your tailnet."
if ($Devices) { Start-Process -FilePath $VPyw -ArgumentList "-m flowscope_desktop --devices" -WorkingDirectory (Join-Path $AppDir "app"); Say "Connected Devices started." }
if ($Run) { Start-Process -FilePath $VPyw -ArgumentList "-m flowscope_desktop" -WorkingDirectory (Join-Path $AppDir "app"); Say "Started." }
