#!/usr/bin/env bash
# FlowScope Desktop installer for Kali / Debian / Ubuntu (user level, no root).
#   ./install-kali.sh              install or update
#   ./install-kali.sh --autostart  also start minimized to the tray at login
#   ./install-kali.sh --run        launch after installing
#   ./install-kali.sh --devices    launch Connected Devices (its own window) after installing
#   ./install-kali.sh --uninstall  remove the app (keeps settings; add --purge to remove them too)
# This script never runs sudo. If system libraries are missing it prints the exact apt command for you to run.
set -euo pipefail

APP_ID="flowscope-desktop"
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
APPDIR="$DATA/$APP_ID"
BIN="$HOME/.local/bin"
LAUNCHER="$BIN/$APP_ID"
DEV_LAUNCHER="$BIN/flowscope-devices"
DESKTOP="$DATA/applications/$APP_ID.desktop"
DEV_DESKTOP="$DATA/applications/flowscope-devices.desktop"
ICON_SVG="$DATA/icons/hicolor/scalable/apps/$APP_ID.svg"
ICON_PNG="$DATA/icons/hicolor/256x256/apps/$APP_ID.png"
AUTOSTART="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/$APP_ID.desktop"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/$APP_ID"

c_ok=$'\e[32m'; c_warn=$'\e[33m'; c_err=$'\e[31m'; c_dim=$'\e[2m'; c_off=$'\e[0m'
say()  { printf '%s==>%s %s\n' "$c_ok" "$c_off" "$*"; }
warn() { printf '%s[!]%s %s\n' "$c_warn" "$c_off" "$*"; }
die()  { printf '%s[x]%s %s\n' "$c_err" "$c_off" "$*"; exit 1; }

UNINSTALL=0; PURGE=0; RUN=0; AUTO=0; RUNDEV=0
for a in "$@"; do
  case "$a" in
    --uninstall) UNINSTALL=1 ;;
    --purge) PURGE=1 ;;
    --run) RUN=1 ;;
    --devices) RUNDEV=1 ;;
    --autostart) AUTO=1 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) die "Unknown option: $a" ;;
  esac
done

if [ "$(id -u)" = "0" ]; then
  die "Run this as your normal user (for example youruser), not root. It installs into your home folder."
fi

refresh_menus() {
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DATA/applications" >/dev/null 2>&1 || true
  command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$DATA/icons/hicolor" >/dev/null 2>&1 || true
  for k in kbuildsycoca6 kbuildsycoca5; do
    if command -v "$k" >/dev/null 2>&1; then "$k" >/dev/null 2>&1 || true; break; fi
  done
}

if [ "$UNINSTALL" = "1" ]; then
  say "Removing FlowScope Desktop"
  rm -rf "$APPDIR"
  rm -f "$LAUNCHER" "$DEV_LAUNCHER" "$DESKTOP" "$DEV_DESKTOP" "$ICON_SVG" "$ICON_PNG" "$AUTOSTART"
  if [ "$PURGE" = "1" ]; then rm -rf "$CONF"; say "Settings removed ($CONF)"; else echo "${c_dim}Settings kept in $CONF (use --uninstall --purge to remove).${c_off}"; fi
  refresh_menus
  say "Done."
  exit 0
fi

[ -d "$SRC/flowscope_desktop" ] || die "Run this from the unzipped FlowScope-Desktop folder (flowscope_desktop/ not found next to it)."

# ---------------------------------------------------------------- Python
PY="$(command -v python3 || true)"
[ -n "$PY" ] || die "python3 not found. Run:  sudo apt install -y python3 python3-venv   then run this script again."
"$PY" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' || die "Python 3.9 or newer is needed."
say "Using $("$PY" --version) at $PY"

# ---------------------------------------------------------------- system libraries Qt needs (checked, never installed here)
need=()
have_pkg() { dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"; }
have_lib() { ldconfig -p 2>/dev/null | grep -q "$1" || /sbin/ldconfig -p 2>/dev/null | grep -q "$1"; }
if command -v dpkg-query >/dev/null 2>&1; then
  for pair in "libxcb-cursor0:libxcb-cursor.so.0" "libxkbcommon-x11-0:libxkbcommon-x11.so.0" "libxcb-icccm4:libxcb-icccm.so.4" \
              "libxcb-keysyms1:libxcb-keysyms.so.1" "libxcb-image0:libxcb-image.so.0" "libxcb-render-util0:libxcb-render-util.so.0" \
              "libxcb-shape0:libxcb-shape.so.0" "libegl1:libEGL.so.1" "libgl1:libGL.so.1" \
              "libfontconfig1:libfontconfig.so.1" "libdbus-1-3:libdbus-1.so.3"; do
    pkg="${pair%%:*}"; lib="${pair#*:}"
    have_pkg "$pkg" || have_lib "$lib" || need+=("$pkg")
  done
  "$PY" -c "import ensurepip, venv" >/dev/null 2>&1 || need+=("python3-venv")
fi
if [ "${#need[@]}" -gt 0 ]; then
  warn "Some system libraries Qt uses are missing. This script does not use sudo; run this yourself:"
  echo
  echo "    sudo apt install -y ${need[*]}"
  echo
  if printf '%s\n' "${need[@]}" | grep -qx python3-venv; then
    die "python3-venv is required to continue. Run the command above, then run ./install-kali.sh again."
  fi
  warn "Continuing the install. If the window does not open, run the command above and start FlowScope Desktop again."
fi

# ---------------------------------------------------------------- virtual environment
mkdir -p "$APPDIR" "$BIN"
if [ ! -x "$APPDIR/venv/bin/python" ]; then
  say "Creating virtual environment in $APPDIR/venv"
  "$PY" -m venv "$APPDIR/venv"
fi
say "Installing PySide6 (Qt), pyqtgraph and psutil into the virtual environment (first run downloads about 100 MB)"
"$APPDIR/venv/bin/python" -m pip install --disable-pip-version-check -q --upgrade pip
"$APPDIR/venv/bin/python" -m pip install --disable-pip-version-check -q --upgrade -r "$SRC/requirements.txt"

# ---------------------------------------------------------------- app files
say "Copying the app to $APPDIR/app"
rm -rf "$APPDIR/app.new"
mkdir -p "$APPDIR/app.new"
cp -r "$SRC/flowscope_desktop" "$APPDIR/app.new/"
find "$APPDIR/app.new" -name '__pycache__' -prune -exec rm -rf {} +
rm -rf "$APPDIR/app"
mv "$APPDIR/app.new" "$APPDIR/app"
cp -f "$SRC/README.txt" "$APPDIR/" 2>/dev/null || true
"$APPDIR/venv/bin/python" -m compileall -q "$APPDIR/app" >/dev/null 2>&1 || true

# -P (Python 3.11+): never import modules from the folder the launcher is started in
PYFLAGS=""
"$APPDIR/venv/bin/python" -P -c pass >/dev/null 2>&1 && PYFLAGS="-P"

cat > "$LAUNCHER" <<EOF
#!/bin/sh
# FlowScope Desktop launcher (created by install-kali.sh)
export PYTHONPATH="$APPDIR/app\${PYTHONPATH:+:\$PYTHONPATH}"
exec "$APPDIR/venv/bin/python" $PYFLAGS -m flowscope_desktop "\$@"
EOF
chmod 755 "$LAUNCHER"

cat > "$DEV_LAUNCHER" <<EOF
#!/bin/sh
# FlowScope Connected Devices launcher (created by install-kali.sh): local discovery, its own window, no server needed
export PYTHONPATH="$APPDIR/app\${PYTHONPATH:+:\$PYTHONPATH}"
exec "$APPDIR/venv/bin/python" $PYFLAGS -m flowscope_desktop --devices "\$@"
EOF
chmod 755 "$DEV_LAUNCHER"

# ---------------------------------------------------------------- icon and menu entry
mkdir -p "$(dirname "$ICON_SVG")" "$(dirname "$ICON_PNG")" "$(dirname "$DESKTOP")"
cp -f "$SRC/flowscope_desktop/assets/flowscope-desktop.svg" "$ICON_SVG"
cp -f "$SRC/flowscope_desktop/assets/flowscope-desktop.png" "$ICON_PNG"
write_desktop() {
  cat > "$1" <<EOF
[Desktop Entry]
Type=Application
Name=FlowScope Desktop
GenericName=Network Analyzer
Comment=Live device map, flows, threats and router management for your FlowScope server
Exec=$LAUNCHER $2
Icon=$APP_ID
Terminal=false
Categories=Network;Monitor;System;Qt;
Keywords=network;monitor;noc;flows;tailscale;router;threats;
StartupNotify=true
StartupWMClass=$APP_ID
EOF
}
write_desktop "$DESKTOP" ""
cat > "$DEV_DESKTOP" <<EOF
[Desktop Entry]
Type=Application
Name=FlowScope Connected Devices
GenericName=Connected Devices and SIEM
Comment=Every device this computer is connected to or can see, plus device details, SIEM search and alerts with logs from other devices, and router access with confirmed changes (local)
Exec=$DEV_LAUNCHER
Icon=$APP_ID
Terminal=false
Categories=Network;Monitor;System;Qt;
Keywords=network;devices;connections;arp;neighbors;tailscale;topology;siem;splunk;logs;alerts;
StartupNotify=true
StartupWMClass=flowscope-devices
EOF
if [ "$AUTO" = "1" ]; then
  mkdir -p "$(dirname "$AUTOSTART")"
  write_desktop "$AUTOSTART" "--tray"
  say "Autostart enabled (starts in the tray at login)"
fi
refresh_menus

# ---------------------------------------------------------------- check
if "$LAUNCHER" --version >/dev/null 2>&1; then
  say "Installed: $("$LAUNCHER" --version)"
else
  warn "The launcher did not start cleanly. Run $LAUNCHER in a terminal to see the error."
fi
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) warn "$BIN is not on your PATH. Use the menu entry, or add this to ~/.zshrc:  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac
echo
say "Open it from the KDE menu (Internet / System > FlowScope Desktop) or run:  $APP_ID"
say "Connected Devices and SIEM on their own: KDE menu > FlowScope Connected Devices, or run:  flowscope-devices"
echo "${c_dim}Default server: https://your-server.your-tailnet.ts.net:8451  (change it in Settings). Uninstall: ./install-kali.sh --uninstall${c_off}"
if [ "$RUN" = "1" ]; then
  nohup "$LAUNCHER" >/dev/null 2>&1 &
  say "Started."
fi
if [ "$RUNDEV" = "1" ]; then
  nohup "$DEV_LAUNCHER" >/dev/null 2>&1 &
  say "Connected Devices started."
fi
