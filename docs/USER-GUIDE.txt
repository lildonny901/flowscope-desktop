FlowScope Desktop 1.4.0
=======================

A native desktop app (Qt / PySide6) for your FlowScope network analyzer server. It does not use a web
browser. It reads the FlowScope HTTPS API over your tailnet and shows:

  Monitor         Overview, Device Map (animated live flows), Devices, Data Path, Traffic
  Detect          Issues & Spikes, Threats, Wireless (access points, clients, Bluetooth / BLE,
                  wireless alerts, sensors; needs FlowScope server 1.4.0)
  Infrastructure  Routers (inventory, NAT chain, guarded changes, backups, audit log)
  Tools           Analysis (protocols, top talkers, conversation matrix, DNS log, bandwidth history,
                  flow search, PCAP export), Toolkit (ping, traceroute, DNS incl. ALL, TLS certificate,
                  HTTP headers, banner grab, whois, ASN, subnet calculator, MAC vendor, port check and
                  Wake-on-LAN with confirmation, hash / encode / decode, bandwidth test), Tracers, TriKey Live
  System          Settings (server URL, connection test, theme, frame-rate cap, notifications)

Double-click any device (map, devices table, data path) to open its own window: performance graphs,
a Task Manager (with the FlowScope Agent), flows, spikes and identification evidence.

Default server: https://your-server.your-tailnet.ts.net:8451  (change it in Settings).
The computer must be signed in to the same Tailscale tailnet as the server.


1. Install on Kali Linux (KDE Plasma)
-------------------------------------
    cd ~/Downloads && unzip -o FlowScope-Desktop.zip && cd FlowScope-Desktop && ./install-kali.sh

  * Installs for your user only (no sudo): a Python virtual environment in
    ~/.local/share/flowscope-desktop, the launcher ~/.local/bin/flowscope-desktop, an icon and a
    KDE menu entry (Internet / System > FlowScope Desktop).
  * If Qt needs a system library that is missing (for example libxcb-cursor0), the installer prints
    the exact "sudo apt install -y ..." line for you to run yourself, then carries on.
  * Options:  --run (start afterwards)   --autostart (start in the tray at login)
              --uninstall   --uninstall --purge (also removes settings)
  * First install downloads about 100 MB (PySide6 Essentials, pyqtgraph, numpy).

  Start:   flowscope-desktop        (or from the menu)
           flowscope-desktop --server=https://other-host:8451
           flowscope-desktop --tray (start hidden in the system tray)


2. Install on Windows 10 / 11
-----------------------------
  1. Install Python 3.9 or newer from https://www.python.org/downloads/ (tick "Add python.exe to PATH").
  2. Unzip FlowScope-Desktop.zip, open the FlowScope-Desktop folder.
  3. Double-click run-windows.bat. The first run installs for your user only (no administrator
     rights) into %LOCALAPPDATA%\FlowScope-Desktop and adds Start Menu > FlowScope > FlowScope Desktop.
     Later runs start the app directly.
  Or in PowerShell:
     powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Run
  Remove:
     powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Uninstall


3. Keeping CPU and heat low
---------------------------
  * Data refreshes only for the section you are looking at; health, devices and issues keep updating
    in the background at a slower rate.
  * Minimized or hidden in the tray: polling slows to the essentials and map animation stops.
  * Settings > Frame-rate cap (default 30 FPS), Refresh mode (adaptive / normal / eco) and
    Animations on/off. Eco doubles every refresh interval.
  * All network calls run on worker threads, so the window never freezes while the server is slow.


4. Server versions
------------------
  Works with FlowScope server 1.2 and 1.3. Sections that need 1.3.0 (Threats, Spikes, Routers,
  Analysis from capture, Agents / Task Manager, device identification evidence) show
  "Requires FlowScope server 1.3.0" on an older server instead of failing.


5. Safety
---------
  * Router credentials are typed into a dialog and sent only to your FlowScope server over HTTPS. The
    server encrypts them; this app never writes them to disk or logs and clears the fields after sending.
  * Router changes are plan -> review -> Confirm. The app shows the exact commands and diff. Anything
    that opens a port or permits outside traffic shows a red warning and needs a second checkbox.
    Plans expire after 2 minutes, a backup is taken before applying, and every step is in the audit log.
    Backups can be turned into a rollback plan, which you confirm the same way.
  * Ending a process on a device always asks for confirmation first and goes through the FlowScope
    Agent on that device; the server refuses system-critical processes.
  * Malware scans run on the device itself through the agent (ClamAV when installed, plus heuristics).
    Threat detection on the network side uses traffic metadata only.
  * Nothing here needs sudo. Commands that do (packet capture rights on the server, system libraries)
    are shown for you to run yourself.


6. Troubleshooting
------------------
  * "Could not load the Qt platform plugin xcb": run the sudo apt line the installer printed
    (usually: sudo apt install -y libxcb-cursor0).
  * Blank or flickering window on Wayland: start with  QT_QPA_PLATFORM=xcb flowscope-desktop
  * "Offline" in the status bar: check that Tailscale is up on this computer and open
    Settings > Test connection.
  * Tray icon missing: the desktop has no system tray; alerts still appear inside the app.
  * Settings file: ~/.config/flowscope-desktop/config.json (Windows: %APPDATA%\FlowScope-Desktop).


7. Tests (optional)
-------------------
    python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
    QT_QPA_PLATFORM=offscreen .venv/bin/python -m pytest -q tests
    FLOWSCOPE_LIVE=https://your-server.your-tailnet.ts.net:8451 .venv/bin/python -m pytest -q tests/test_live.py   (read-only)
