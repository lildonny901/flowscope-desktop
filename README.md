# FlowScope 2.0.0 — Offline + Networks

This is the current offline FlowScope desktop app. It replaces the earlier desktop console for Linux and no longer needs a separate FlowScope server.

FlowScope finds the devices on your network and shows how data flows between them. It runs entirely on your own computer, at **http://127.0.0.1:8451/**. After you install it, **you don't need the internet or Tailscale** to use it.

This edition is for **Linux**: Kali, Debian, Ubuntu and other systems that use apt.

## What FlowScope does

- Finds computers, phones, printers, routers and other devices on the networks you choose.
- Shows those devices in a list and on an interactive device map.
- Optionally checks 12 common ports to show which services are open on each device.
- Displays local traffic and helps you find connection problems.

## Install the easy way

1. Close FlowScope if you already have it open.
2. Open **Terminal**.
3. Copy and paste this command and press **Enter**:

       curl -fsSLo /tmp/flowscope-install.sh https://github.com/lildonny901/FlowScope/releases/download/v2.0.0/install.sh && bash /tmp/flowscope-install.sh

4. If asked, type your computer password and press **Enter**. You won't see the letters while typing; this is normal.
5. When it says **FlowScope 2.0.0 is installed**, open your app menu, search for **FlowScope**, and click it. If you have a Desktop folder, the installer also adds a FlowScope shortcut there.

Installing can download needed packages. Once it is installed, the app works offline.

## Install from the downloaded ZIP

1. Download **[FlowScope-Offline-2.0.0.zip](https://github.com/lildonny901/flowscope-desktop/releases/download/v2.0.0/FlowScope-Offline-2.0.0.zip)**.
2. Open Terminal and run:

       cd ~/Downloads
       unzip FlowScope-Offline-2.0.0.zip
       cd FlowScope
       bash install.sh

   You can also right-click the ZIP file in your file manager, choose **Extract Here**, then right-click inside the extracted **FlowScope** folder and choose **Open Terminal Here**.
3. Open **FlowScope** from your app menu.

The installer adds any missing packages (**python3**, **python3-gi**, **gir1.2-gtk-3.0**, **gir1.2-webkit2-4.1**, **iproute2**, **iputils-ping**), installs FlowScope for your user only, and creates the app menu entry. Don't run the installer itself with **sudo**.

## Use the Networks tab

The first time you open FlowScope, it asks **"Which networks should FlowScope scan?"** Nothing is scanned until you save your choice.

1. Tick the connections you want to scan:
   - **Local:** your Ethernet or Wi-Fi network. These are ticked to start with.
   - **VPN:** connected VPN networks, such as WireGuard. These are off until you tick them.
   - **Tailscale:** the devices in your own Tailscale network, with their names when available. These are off until you tick them.
2. Press **Save selection**.
3. Click **Scan selected networks** to look for devices, or **Scan + light port check** to also check common ports.

Open the **Networks** tab in the main menu at any time to change your selection. FlowScope remembers your choice and automatically scans the selected networks every 10 minutes. Each result says which network and connection the device was found on.

To finish, close the FlowScope window. This also stops the built-in server.

## Safety

**FlowScope scans only the networks your computer is connected to and that you selected. It never scans the internet.** It refuses public internet addresses and addresses outside your selected networks. Internet lookups, such as whois and threat-feed downloads, are turned off.

- A single sweep covers at most 1,024 addresses on a network; larger networks are limited automatically.
- Tailscale discovery checks only known devices in your tailnet.
- Only scan networks that you own or have permission to check.
- The app's server listens only on your own computer (127.0.0.1), so other devices can't open it.

## Update

Close FlowScope and repeat the install steps with the newer version. Your saved history and network choices are kept.

## Uninstall

Close FlowScope, open Terminal and run:

    bash ~/.local/share/flowscope-app/uninstall.sh

This removes the app, its menu entry and its Desktop shortcut. It keeps your saved history and settings in case you install FlowScope again.

To remove your saved history and settings too, run this before removing the app, or later from the unzipped **FlowScope** folder:

    bash uninstall.sh --purge

System packages installed for FlowScope are left in place because other programs may use them.

## If something goes wrong

- **The installer says it can't find a file:** unzip the whole download, open Terminal inside the **FlowScope** folder, and run **bash install.sh** again.
- **unzip: command not found:** install it with **sudo apt-get install unzip**, or use the easy install command above.
- **The Desktop shortcut doesn't open:** use the app menu, or right-click the shortcut and choose **Allow Launching**. From Terminal, run **~/.local/bin/flowscope**.
- **The browser says "This site can't provide a secure connection":** open FlowScope from its app menu. If your browser changes the address to HTTPS, add **http://127.0.0.1:8451/** as an exception in that browser.
- **FlowScope opens an old server saved from a previous version:** close it and run **~/.local/bin/flowscope --use-local**, then open FlowScope again.
- **FlowScope says it can't reach its server:** another program may be using port 8451. Close that program and try again.
- **A VPN or Tailscale network is missing:** connect to it, then reopen the **Networks** tab.
- **Need more details:** the log is in **~/.local/share/flowscope-app/run/server.log**. Check whether the server is running with **~/.local/bin/flowscope --server-status**.

## License

See [LICENSE](LICENSE).
