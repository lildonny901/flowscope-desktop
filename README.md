# FlowScope Desktop 1.5.0

**A native desktop console for FlowScope.** FlowScope Desktop (Qt / PySide6) connects to your FlowScope server over your tailnet and presents the whole network as a fast, native application: no browser, smooth animated live flows, per-device windows and system-tray alerts.

![Overview](screenshots/overview.png)

## Features

- **Monitor.** Overview, animated Device Map, Devices, Connected Devices, Data Path and Traffic.
- **Detect.** Issues and spikes, Threats, and a Kismet-style **Wireless** view: access points (hidden SSIDs, encryption, signal history), clients (randomized-MAC flag, probe requests), Bluetooth / BLE devices, wireless alerts (evil twin, deauth floods, new devices, probe-heavy clients) and sensor enrolment.
- **Infrastructure.** Routers: inventory, NAT chain, guarded changes with backups and an audit log.
- **Toolkit.** Ping, traceroute, DNS (all record types), whois / ASN, subnet calculator, MAC vendor, TLS certificate inspector, HTTP headers, banner grab, bandwidth test, hash / base64 / URL encode-decode, plus port check and Wake-on-LAN behind a confirmation dialog.
- **Tools.** Analysis (protocols, top talkers, conversation matrix, DNS log, bandwidth history, flow search, PCAP export), Tracers, TriKey Live.
- **Connected Devices (new in 1.5.0).** A native view, also available in its own window, that shows every device the computer it runs on is connected to or can see: a live topology map with this computer in the center linked to the gateway, local devices, Tailscale peers and internet hosts grouped by organization; a sortable, filterable device table; the full connections list with the owning process; a "This computer" tab (interfaces, routes, gateway, DNS, Wi-Fi, Tailscale, listening ports); and a details panel for each device. Includes MAC vendor lookup, auto-refresh and CSV / JSON export. Discovery is fully passive: it reads local connection, neighbor and route tables and listens for mDNS / SSDP announcements, and never scans or probes. It runs on the local computer and does not need the FlowScope server.
- **Per-device windows.** Double-click any device for performance graphs, a Task Manager (with the FlowScope Agent), flows, spikes and identification evidence.
- **System tray.** Notifications, start hidden at login, close-to-tray.
- **Themes and performance controls** (frame-rate cap) in Settings.

![Device map](screenshots/map.png)
![Devices](screenshots/devices.png)
![Analysis](screenshots/analysis.png)
![Device performance](screenshots/device-performance.png)

## Connected Devices

![Connected Devices topology](screenshots/connected-devices-topology.png)
![Connected Devices table](screenshots/connected-devices-table.png)
![Connected Devices details](screenshots/connected-devices-details.png)

## Install

| Platform | Steps |
|---|---|
| Kali / Debian / Ubuntu | ./install-kali.sh (user-local, no sudo): creates a virtual environment, the flowscope-desktop launcher and a KDE menu entry. Options: --run, --devices, --autostart, --uninstall |
| Connected Devices on Kali | ./install-kali.sh --devices (installs, then opens Connected Devices), then start it any time with flowscope-devices or from the KDE menu under FlowScope Connected Devices |
| Windows 10 / 11 | Install Python 3.9+, then run-windows.bat, or powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Run |
| Connected Devices on Windows | Double-click run-devices-windows.bat (no administrator rights needed) |

Start with flowscope-desktop, or point it at another server with flowscope-desktop --server=https://your-server:8451. The computer must be signed in to the same Tailscale tailnet as the FlowScope server (companion repository: flowscope-network-analyzer). See docs/USER-GUIDE.txt for the full guide.

Screenshots in this repository were captured against a seeded test network with placeholder names and addresses.

## Source code

The source code in this repository is encrypted with [git-crypt](https://github.com/AGWA/git-crypt) so it cannot be copied or misused.
The README, documentation, screenshots and user-facing install scripts stay readable.
Access to the source is available on request: open an issue or contact the repository owner [@lildonny901](https://github.com/lildonny901).
Once you have a key file: `git clone <repo-url> && cd <repo> && git-crypt unlock /path/to/key`.

## License

Copyright (c) 2026 Buford. All rights reserved. See [LICENSE](LICENSE).
