# FlowScope 2.2.0 — Network Tools + Windows

This is the current offline FlowScope desktop app. It replaces the earlier desktop console and no longer needs a separate FlowScope server. Version 2.1.0 adds a Windows build; the earlier Windows console remains available in the older releases.

FlowScope finds the devices on your network and shows how data flows between them. It runs entirely on your own computer, at **http://127.0.0.1:8451/**. After you install it, **you don't need the internet or Tailscale** to use it.

Version 2.2.0 lets you save or print your results as CSV, PDF, JSON or a printable report. It works on full-size screens, phones and tablets, and includes versions for Linux and Windows.

## Downloads

| System | Download |
| --- | --- |
| Linux (Kali, Debian, Ubuntu) | [FlowScope-2.2.0-public.zip](https://github.com/lildonny901/flowscope-desktop/releases/download/v2.2.0/FlowScope-2.2.0-public.zip) and [install.sh](https://github.com/lildonny901/flowscope-desktop/releases/download/v2.2.0/install.sh) |
| Windows 10 and 11 (64-bit) | [FlowScope-Windows-2.2.0-public.zip](https://github.com/lildonny901/flowscope-desktop/releases/download/v2.2.0/FlowScope-Windows-2.2.0-public.zip) and [install.ps1](https://github.com/lildonny901/flowscope-desktop/releases/download/v2.2.0/install.ps1) |
| Checksums | [SHA256SUMS](https://github.com/lildonny901/flowscope-desktop/releases/download/v2.2.0/SHA256SUMS) |

## What FlowScope does

- Finds computers, phones, printers, routers and other devices on the networks you choose.
- Shows those devices in a list and on an interactive device map.
- Optionally checks 12 common ports to show which services are open on each device.
- Runs real network tools on any device it finds: ping, traceroute, a quick nmap scan, curl and WhatWeb.
- Displays local traffic and helps you find connection problems.

## Install on Linux

### Install from this ZIP

1. Close FlowScope if you already have it open.
2. Open **Terminal**.
3. Copy and paste this command and press **Enter**:

       cd ~/Downloads
       unzip FlowScope-2.2.0-public.zip
       cd FlowScope
       bash install.sh

4. If asked, type your computer password and press **Enter**. You won't see the letters while typing; this is normal.
5. When it says **FlowScope offline edition installed**, open your app menu, search for **FlowScope**, and click it.

### From the downloaded ZIP

1. Download **FlowScope-2.2.0-public.zip**.
2. Open Terminal and run:

       cd ~/Downloads
       unzip FlowScope-2.2.0-public.zip
       cd FlowScope
       bash install.sh

3. Open **FlowScope** from your app menu.

The installer adds any missing packages (**python3**, **python3-gi**, **gir1.2-gtk-3.0**, **gir1.2-webkit2-4.1**, **iproute2**, **iputils-ping**) and installs FlowScope for your user only. Don't run the installer itself with **sudo**.

For the network tools, install the real programs if they are missing:

    sudo apt install nmap whatweb curl traceroute

## Install on Windows

1. Download **FlowScope-Windows-2.2.0-public.zip**.
2. Right-click the ZIP file and choose **Extract All...**, then click **Extract**.
3. Open the extracted folder and double-click **install.bat**.
   If Windows asks, allow PowerShell to run it. It installs FlowScope for your user only, so no administrator is needed.
4. FlowScope opens. Later, open the **Start** menu, type **FlowScope** and press **Enter**.

Or, in PowerShell, from the extracted folder:

    powershell -ExecutionPolicy Bypass -File .\install.ps1

Add **-Desktop** to also get a Desktop shortcut. If you don't want to install it, open the **FlowScope** folder and double-click **FlowScope.exe**.

FlowScope shows its window with Microsoft Edge WebView2, which comes with Windows 11 and most Windows 10 computers. If WebView2 isn't available, FlowScope opens in your default web browser and shows a small FlowScope window. Close that small window to stop FlowScope.

### Network tools on Windows

- **Ping** uses `ping.exe`. **Traceroute** uses `tracert.exe`. **curl** uses `curl.exe`, which is included with Windows 10 and Windows 11.
- **Quick nmap scan** needs Nmap for Windows. If it isn't installed, FlowScope says so. Get it from [nmap.org/download.html](https://nmap.org/download.html), then restart FlowScope.
- **WhatWeb** needs Ruby and usually isn't installed on Windows. If it's missing, FlowScope says so. You can install it with WSL (`sudo apt install whatweb` inside WSL) or with Ruby for Windows.
- **Tailscale ping** uses `C:\Program Files\Tailscale\tailscale.exe`.

## Save or print your results

1. Open the page you want, such as **Devices**, **Traffic**, **Networks** or **Toolkit**.
2. Click **Export / Print** at the top of the page, or the **Export / Print** button next to a list or result.
3. Choose the output you want and how to save it:
   - **CSV**: open the results in Excel, LibreOffice or another spreadsheet.
   - **PDF**: save a document with a title, the date and numbered pages.
   - **JSON**: save all fields for use in another app.
   - **Print**: open a clean preview, then click **Print now**. You can also save the preview as a printable HTML file.

Exports use the current search, filters and sorting on the Devices, Traffic, Data Explorer and other sortable views. CSV and JSON include every field. For wide lists, PDF and print show a readable selection of columns; tick **Include every field in PDF and print** to include the rest.

File names include the report name, date and time, for example **FlowScope-devices-2027-01-02_09-30-00.pdf**. In a web browser, the files download normally. In the FlowScope desktop window, they are saved automatically in your **Downloads** folder, and FlowScope tells you where. If you save two files with the same name in the desktop app, FlowScope keeps both.

You can also press **Ctrl+P** (or **Command+P** on a Mac) to preview the current page. Exporting and creating these files does not need the internet. The separate TriKey Vault uses its own export controls. Exported files can contain information about your network, so check them before sharing.

## Use the Networks tab

Every network this computer is connected to is on by default. You do not have to tick anything to use the network tools.

1. The connections FlowScope can use are listed, all ticked to start with:
   - **Local:** your Ethernet or Wi-Fi network.
   - **VPN:** connected VPN networks, such as WireGuard or OpenVPN.
   - **Tailscale:** the devices in your own Tailscale network, with their names when available.
   Untick any network you want to leave out.
2. Press **Save selection** only if you changed the ticks.
3. Click **Scan selected networks** to look for devices, or **Scan + light port check** to also check common ports.

Open the **Networks** tab in the main menu at any time to change your selection. FlowScope remembers your choice and automatically scans the selected networks every 10 minutes. Each result says which network and connection the device was found on.

## Device network tools

Any device FlowScope finds on a Local, VPN or Tailscale connection can be checked with the real programs installed on your computer. FlowScope shows their actual output as it arrives.

Open the tools from the **Device network tools** panel in **Toolkit**, or press **Tools** next to a device (or right-click it) in **Networks**, **Devices** or **Device Map**.

- **Ping:** ICMP ping. If a Tailscale device doesn't answer, FlowScope tries `tailscale ping`, and then a TCP connection. The result says which method worked.
- **Traceroute:** `traceroute` on Linux (`tracepath` if traceroute isn't installed), or `tracert` on Windows.
- **Quick nmap scan:** `nmap -T4 -F`, with optional service detection (`-sV`). One device, or a selected subnet no larger than /24.
- **curl:** a GET or HEAD request that shows headers, status and timing.
- **WhatWeb:** identifies web technologies at the low aggression level (1).

## Only your own connected networks

**FlowScope only works on networks this computer is connected to, plus this computer itself. It never scans the internet.** Networks you untick in the Networks tab are left out. Every tool uses the same list of allowed networks. Public internet addresses, and names that point outside your own networks, are refused, and the address is checked again right before each tool runs. Internet lookups, such as whois and threat-feed downloads, are turned off.

- A single sweep covers at most 1,024 addresses on a network; larger networks are limited automatically.
- Tailscale discovery checks only known devices in your tailnet.
- Only scan networks that you own or have permission to check.
- The app's server listens only on your own computer (127.0.0.1), so other devices can't open it.

## Update

Close FlowScope and repeat the install steps with the newer version. Your saved history and network choices are kept.

## Uninstall

**Linux:** close FlowScope, open Terminal and run:

    bash ~/.local/share/flowscope-app/uninstall.sh

**Windows:** open PowerShell and run:

    powershell -ExecutionPolicy Bypass -File "%LOCALAPPDATA%\Programs\FlowScope\uninstall.ps1"

Your saved history and settings are kept in case you install FlowScope again.

## If something goes wrong

- **Linux: the installer says it can't find a file:** unzip the whole download, open Terminal inside the **FlowScope** folder, and run **bash install.sh** again.
- **Linux: the Desktop shortcut doesn't open:** use the app menu, or right-click the shortcut and choose **Allow Launching**.
- **Windows: install.bat doesn't install:** open the extracted folder, click the address bar, type `powershell` and press Enter, then run `.\install.ps1` and read the message it shows.
- **Windows: SmartScreen says "Windows protected your PC":** the app isn't code-signed. If you downloaded it from this page, click **More info**, then **Run anyway**.
- **A tool says it isn't installed:** follow the note it shows to install that program.
- **A VPN or Tailscale network is missing:** connect to it, then reopen the **Networks** tab.
- **FlowScope says it can't reach its server:** another program may be using port 8451. Close that program and try again.
- **Need more details:** on Linux the log is in **~/.local/share/flowscope-app/run/server.log**; on Windows it is in **%LOCALAPPDATA%\FlowScope\run\server.log**.

## Use FlowScope on a phone or tablet

FlowScope's layout adjusts automatically to smaller screens. Tap **Menu** at the top to switch between pages. On the Device Map, pinch to zoom, drag to move around, tap a device to see its details, or press and hold a device for more actions.

If you have an HTTPS address for your FlowScope server, you can add it to your Home Screen:

- **iPhone or iPad:** open that address in Safari, tap **Share**, then **Add to Home Screen**, then **Add**.
- **Android:** open that address in Chrome and tap **Install FlowScope**, or open the Chrome menu and choose **Add to Home screen** or **Install app**.

The default installation still listens only on the computer where FlowScope is installed. Installing FlowScope does not open it to other devices or change your firewall. Only the app's interface files are saved for offline use; live network data always comes from your FlowScope server.

## What's new in 2.2.0

- Added **Export / Print** to every output page, with CSV, PDF, JSON and a printable view.
- Exports work offline and save directly to the Downloads folder when using the desktop app.
- Includes the full-screen and mobile layouts from earlier versions.

## What's new in 2.1.2

- Every tab now uses the full width of the screen. Wide screens show related panels side by side.
- The layout adapts to phones and tablets, with a compact menu, larger touch controls, and pinch, pan and tap controls on the Device Map.
- FlowScope can be added to the Home Screen on iPhone, iPad and Android when opened through HTTPS (or on the computer itself through localhost).

## What's new in 2.1.1

- The Device Map now fills the full width of the window. Device details open as a panel on top of the map that you can hide and show again.
- Fixed a problem that stopped part of the Routers page (the port-mapping form) from loading.
- FlowScope still runs only on your own computer and does not send reports anywhere.
