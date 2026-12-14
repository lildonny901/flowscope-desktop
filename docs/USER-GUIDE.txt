FlowScope Desktop 1.5.0
=======================

A native desktop app (Qt / PySide6) for your FlowScope network analyzer server. It does not use a web
browser. It reads the FlowScope HTTPS API over your tailnet and shows:

  Monitor         Overview, Device Map (animated live flows), Devices, Connected Devices (local, see
                  section 3), Data Path, Traffic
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
  * Options:  --run (start afterwards)   --devices (start Connected Devices afterwards)
              --autostart (start in the tray at login)
              --uninstall   --uninstall --purge (also removes settings)
  * First install downloads about 100 MB (PySide6 Essentials, pyqtgraph, numpy, psutil).
  * Also adds the launcher ~/.local/bin/flowscope-devices and the menu entry
    FlowScope Connected Devices.

  Start:   flowscope-desktop        (or from the menu)
           flowscope-desktop --server=https://other-host:8451
           flowscope-desktop --tray (start hidden in the system tray)
           flowscope-devices        (Connected Devices in its own window, no server needed)


2. Install on Windows 10 / 11
-----------------------------
  1. Install Python 3.9 or newer from https://www.python.org/downloads/ (tick "Add python.exe to PATH").
  2. Unzip FlowScope-Desktop.zip, open the FlowScope-Desktop folder.
  3. Double-click run-windows.bat. The first run installs for your user only (no administrator
     rights) into %LOCALAPPDATA%\FlowScope-Desktop and adds Start Menu > FlowScope > FlowScope Desktop.
     Later runs start the app directly.
  4. Double-click run-devices-windows.bat to open Connected Devices in its own window (also in
     Start Menu > FlowScope > FlowScope Connected Devices).
  Or in PowerShell:
     powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Run
     powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Devices    (Connected Devices)
     add -Desktop to put both shortcuts on the desktop
  Remove:
     powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Uninstall


3. Connected Devices (runs on this computer, no server needed)
--------------------------------------------------------------
Shows every device the computer FlowScope runs on is connected to or can see, in its own native
window (flowscope-devices) and as the Monitor > Connected Devices section of the main app.

  Topology        This computer in the center, linked to the gateway, local devices, Tailscale
                  peers and internet hosts grouped by organization (Google, GitHub, Cloudflare, AWS
                  and so on, or the reverse-DNS domain). Live links pulse while connections are open.
                  Click a node for details, scroll to zoom, drag to pan, double-click to fit.
  Devices         Sortable, filterable table: status, name, address, type, network, vendor or
                  organization, MAC, connection count, processes, ports, bytes, first / last seen.
                  Filter by network and type; right-click to copy or jump to the map.
  Connections     Every live connection: protocol, remote address and port, local port, state,
                  owning process and PID, bytes and round-trip time where the system reports them.
  This computer   Interfaces and addresses, routes, gateway, DNS servers, Wi-Fi network, Tailscale,
                  ports listening on this computer and which data source each part came from.
  Details panel   For the selected device: addresses, MAC and vendor, names, network, role,
                  traffic, first / last seen, why it was given its type, processes talking to it,
                  its connections, ports and announced services.

  Refreshes every 2 / 5 / 10 / 30 seconds (or paused), Refresh now with F5, Export saves the device
  list (CSV) or the full snapshot (JSON).

  Where the data comes from (read-only):
    Linux    ss -tunapi, ip neigh, ip route, ip addr / link, /etc/resolv.conf and resolvectl,
             iwgetid or nmcli (Wi-Fi name), tailscale status --json, psutil when installed.
    Windows  psutil (or netstat -ano + tasklist), arp -a, route print, ipconfig /all,
             netsh wlan show interfaces, tailscale status --json.
    Names    reverse DNS (background, cached; "Names" switch), passive mDNS and SSDP listening
             ("mDNS / SSDP" switch), Tailscale names, and an offline MAC vendor table. On Kali the
             full system OUI database is used too when installed.

  Passive by design: it never sends scans, ping sweeps, port probes, M-SEARCH or mDNS queries, never
  ends processes and never changes anything on the computer or the network. Joining the mDNS / SSDP
  multicast groups makes the system send its normal group-membership report, like any media app.

  What needs more rights:
    * Linux: process names show for your own programs. Sockets owned by root or other users show as
      "(not visible)". Everything else (devices, addresses, ports, bytes) works as a normal user.
    * Windows: works without administrator rights. A few system processes may show only a PID.
      The first time the mDNS / SSDP listener starts, Windows Firewall may ask about Python: allow
      Private networks only. If Windows already holds UDP 5353 or 1900, the listener shows
      "unavailable" and the rest keeps working.
    * Devices that have not talked to this computer recently may not be in the ARP / neighbor table
      yet; they appear as soon as they send traffic or an announcement.


4. Keeping CPU and heat low
---------------------------
  * Data refreshes only for the section you are looking at; health, devices and issues keep updating
    in the background at a slower rate.
  * Minimized or hidden in the tray: polling slows to the essentials and map animation stops.
  * Settings > Frame-rate cap (default 30 FPS), Refresh mode (adaptive / normal / eco) and
    Animations on/off. Eco doubles every refresh interval.
  * All network calls run on worker threads, so the window never freezes while the server is slow.


5. Server versions
------------------
  Works with FlowScope server 1.2 and 1.3. Sections that need 1.3.0 (Threats, Spikes, Routers,
  Analysis from capture, Agents / Task Manager, device identification evidence) show
  "Requires FlowScope server 1.3.0" on an older server instead of failing.


6. Safety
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


7. Troubleshooting
------------------
  * "Could not load the Qt platform plugin xcb": run the sudo apt line the installer printed
    (usually: sudo apt install -y libxcb-cursor0).
  * Blank or flickering window on Wayland: start with  QT_QPA_PLATFORM=xcb flowscope-desktop
  * "Offline" in the status bar: check that Tailscale is up on this computer and open
    Settings > Test connection.
  * Tray icon missing: the desktop has no system tray; alerts still appear inside the app.
  * Connected Devices shows "(not visible)" processes: see section 3, What needs more rights.
  * Settings file: ~/.config/flowscope-desktop/config.json (Windows: %APPDATA%\FlowScope-Desktop).


8. Tests (optional)
-------------------
    python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
    QT_QPA_PLATFORM=offscreen .venv/bin/python -m pytest -q tests
    FLOWSCOPE_LIVE=https://your-server.your-tailnet.ts.net:8451 .venv/bin/python -m pytest -q tests/test_live.py   (read-only)
