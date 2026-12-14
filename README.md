# FlowScope Desktop

**A native desktop console for FlowScope.** FlowScope Desktop (Qt / PySide6) connects to your FlowScope server over your tailnet and presents the whole network as a fast, native application: no browser, smooth animated live flows, per-device windows and system-tray alerts.

![Overview](screenshots/overview.png)

## Features

- **Monitor.** Overview, animated Device Map, Devices, Data Path and Traffic.
- **Detect.** Issues and spikes, Threats, and a Kismet-style **Wireless** view: access points (hidden SSIDs, encryption, signal history), clients (randomized-MAC flag, probe requests), Bluetooth / BLE devices, wireless alerts (evil twin, deauth floods, new devices, probe-heavy clients) and sensor enrolment.
- **Infrastructure.** Routers: inventory, NAT chain, guarded changes with backups and an audit log.
- **Toolkit.** Ping, traceroute, DNS (all record types), whois / ASN, subnet calculator, MAC vendor, TLS certificate inspector, HTTP headers, banner grab, bandwidth test, hash / base64 / URL encode-decode, plus port check and Wake-on-LAN behind a confirmation dialog.
- **Tools.** Analysis (protocols, top talkers, conversation matrix, DNS log, bandwidth history, flow search, PCAP export), Tracers, TriKey Live.
- **Per-device windows.** Double-click any device for performance graphs, a Task Manager (with the FlowScope Agent), flows, spikes and identification evidence.
- **System tray.** Notifications, start hidden at login, close-to-tray.
- **Themes and performance controls** (frame-rate cap) in Settings.

![Device map](screenshots/map.png)
![Devices](screenshots/devices.png)
![Analysis](screenshots/analysis.png)
![Device performance](screenshots/device-performance.png)

## Install

| Platform | Steps |
|---|---|
| Kali / Debian / Ubuntu | ./install-kali.sh (user-local, no sudo): creates a virtual environment, the flowscope-desktop launcher and a KDE menu entry. Options: --run, --autostart, --uninstall |
| Windows 10 / 11 | Install Python 3.9+, then run-windows.bat, or powershell -ExecutionPolicy Bypass -File .\Install-FlowScope.ps1 -Run |

Start with flowscope-desktop, or point it at another server with flowscope-desktop --server=https://your-server:8451. The computer must be signed in to the same Tailscale tailnet as the FlowScope server (companion repository: flowscope-network-analyzer). See docs/USER-GUIDE.txt for the full guide.

Screenshots in this repository were captured against a seeded test network with placeholder names and addresses.

## Source code

The source code in this repository is encrypted with [git-crypt](https://github.com/AGWA/git-crypt) so it cannot be copied or misused.
The README, documentation, screenshots and user-facing install scripts stay readable.
Access to the source is available on request: open an issue or contact the repository owner [@lildonny901](https://github.com/lildonny901).
Once you have a key file: `git clone <repo-url> && cd <repo> && git-crypt unlock /path/to/key`.

## License

Copyright (c) 2026 Buford. All rights reserved. See [LICENSE](LICENSE).
