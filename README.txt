FlowScope Desktop 1.11.0
=======================

A native desktop app (Qt / PySide6) for your FlowScope network analyzer server. It does not use a web
browser. It reads the FlowScope HTTPS API over your tailnet and shows:

  Monitor         Overview, Device Map (animated live flows), Devices, Connected Devices (local, see
                  section 3), Data Path, Traffic
  Detect          Issues & Spikes, Threats, SIEM (local log and event search, correlation alerts,
                  dashboards, Splunk HEC forwarding; logs from other devices, section 6; see section 4), Wireless (access points, clients, Bluetooth / BLE,
                  wireless alerts, sensors; needs FlowScope server 1.4.0)
  Collaborate     Message Board (live board, direct messages, shared alerts and traffic, user roles; section 12)
  Infrastructure  Routers (inventory, NAT chain, guarded changes, backups, audit log), Router access
                  (direct from this computer; see section 5)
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
  * First install downloads about 115 MB (PySide6 Essentials, pyqtgraph, numpy, psutil, paramiko,
    cryptography, keyring).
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
window (flowscope-devices, with Devices, SIEM and Router views: Ctrl+1 / Ctrl+2 / Ctrl+3) and as the
Monitor > Connected Devices section of the main app.

  Topology        This computer in the center, linked to the gateway, local devices, Tailscale
                  peers and internet hosts grouped by organization (Google, GitHub, Cloudflare, AWS
                  and so on, or the reverse-DNS domain). Live links pulse while connections are open.
                  Click a node for details, scroll to zoom, drag to pan, double-click to fit.
  Devices         Sortable, filterable table: status, name, trust, address, type, network, vendor or
                  organization, MAC, connection count, processes, ports, tags, bytes, first / last seen.
                  Filter by network and type. Right-click any device (table or map) for the full menu
                  described below.
  Connections     Every live connection: protocol, remote address and port, local port, state,
                  owning process and PID, bytes and round-trip time where the system reports them.
  This computer   Interfaces and addresses, routes, gateway, DNS servers, Wi-Fi network, Tailscale,
                  ports listening on this computer and which data source each part came from.
  Details panel   For the selected device: addresses, MAC and vendor, names, network, role,
                  traffic, first / last seen, why it was given its type, processes talking to it,
                  its connections, ports and announced services.

  Refreshes every 2 / 5 / 10 / 30 seconds (or paused), Refresh now with F5, Export saves the device
  list (CSV) or the full snapshot (JSON).

  Right-click menu (Devices table and Topology map; Connections rows get it under "Device ..."):
    View details...        Full record, connections and your notes (alias, tags, trust, notes) in one window
    Show on map / View flows / traffic / Show in SIEM (a search pre-filtered to this device)
    Copy                   IP, all addresses, MAC, host name, vendor, name, all as JSON, a summary line
    Label                  Rename / set alias, Tags, Notes, Trust (Trusted / Untrusted / Watch). Saved in
                           ~/.config/flowscope-desktop/devices-notes.json. Watch and Untrusted devices
                           raise SIEM alerts when they appear, come back or leave.
    Tools                  Ping, Traceroute, Reverse DNS, DNS lookup of its name, Whois (public addresses
                           only), Check a TCP port, Open web interface (http / https, plus web ports already
                           seen in use), SSH in a terminal. Each tool opens a panel that shows the exact
                           command first and runs it only when you click Run (Stop ends only that command).
                           Nothing runs in the background.
    Export                 This device as JSON or CSV
    Copy firewall rule     nftables (block / allow / by MAC), iptables, ufw, firewalld, Windows Firewall.
                           Text to copy only: FlowScope never applies firewall rules.
    Forget device          Removes its labels and hides it until it shows new activity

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


  Device details (double-click a device, right-click > View details..., or Full details... in the
  side panel). Everything comes from what this computer already sees; nothing is scanned or probed:
    Overview     first seen, last seen, how long it has been present, connections, traffic in / out,
                 SIEM alerts, a traffic sparkline, vendor, device type and OS guess with the reasons
    Addresses    every IPv4 / IPv6 address, the MAC (with a note when it is a randomized private MAC),
                 vendor, and each name with where it came from (DNS, mDNS, NetBIOS, SSDP, your alias)
    Connections  remote host, port, protocol, service, state, bytes and packets in / out, process, PID
    Processes    the programs on this computer talking to the device
    DNS          names the device looked up, when your DNS server's log (Pi-hole / dnsmasq) is a SIEM source
    SIEM         related events and alerts, with Open in SIEM
    History      every change FlowScope noticed (new address, name, vendor, appeared / went away, trust,
                 router blocks) kept in devices-history.json (chmod 600)
    Router       whether it is blocked on your router, its DHCP lease and reservation, with Block /
                 Unblock / Reserve buttons (these open the confirm flow in section 5)
    Notes        your notes, saved with the device
  Flags show gateway, IPv6 router, DNS server, Tailscale peer, randomized MAC, trust and "Blocked on
  router". The right-click menu has a Details submenu (jump straight to any tab) and a Router submenu
  (Block on router..., Unblock on router..., Block by MAC..., Reserve this address (DHCP)..., Open
  Router view). Active tools (ping, port check, ...) still run only when you click Run.


4. SIEM (built in, runs on this computer)
-----------------------------------------
Detect > SIEM in the main app, and the SIEM view of the flowscope-devices window. Events are indexed
in a local SQLite full-text store (~/.config/flowscope-desktop/siem/events.db, chmod 600; kept 30
days or 500,000 events by default).

  Sources (read only, each one can be turned off in Sources & Forwarding)
    Connected Devices     new / returning / gone devices, new connections (inbound / outbound),
                          traffic totals and rate, after every refresh
    Your user journal     journalctl --user
    System journal        journalctl (only the entries your user may read; adm or systemd-journal
                          group members see everything). Off by default.
    Authentication log    /var/log/auth.log when readable, otherwise sshd / sudo / su from the journal.
                          SSH failures, invalid users, accepted logins and sudo commands become fields
                          (user, src_ip, src_port, action, signature, command).
    Log files             any text log your user can read (Add file...), followed like tail -F
    FlowScope server      issues and threats (main app, while connected)
    Bulwark Endpoint      followed automatically when Bulwark Endpoint Security is installed for your user
      Security            (~/.local/share/bulwark-av/flowscope-events.jsonl; on Windows
                          %LOCALAPPDATA%\bulwark-av\, on macOS ~/Library/Application Support/bulwark-av/).
                          Threats, quarantines, programs frozen for approval, approvals, denials, programs
                          stopped by a scan and startup-item changes. Search: sourcetype=bulwark (or
                          app=bulwark) with fields action, kind, process, pid, path, threat, message.
                          Saved search "Bulwark security events". Bulwark on another computer can send the
                          same events as syslog to the receiver below (they are also tagged sourcetype=bulwark).
    NetSim,               followed automatically the same way when these apps are installed for your user:
      TriKey Vault,         NetSim 8.2+        NetSim's data folder, flowscope-events.jsonl          (sourcetype=netsim)
      Donny AI              TriKey Vault 1.10+ ~/.local/share/trikey-vault/flowscope-events.jsonl  (sourcetype=trikey)
                          Donny AI 3.3+      ~/.donny-ai/flowscope-events.jsonl                    (sourcetype=donnyai)
                          (Windows: NetSim's data folder, %LOCALAPPDATA%\trikey-vault\, %USERPROFILE%\.donny-ai\.)
                          Metadata only: live-session joins / wrong join codes / blocks, wrong TriKey passphrases,
                          lockouts and unlocks, Donny AI commands approved / blocked / run (program name only),
                          cloud-model use and blocked web fetches. Never passwords, keys, prompts or contents.
                          Saved searches "App events (NetSim, TriKey, Donny AI)", "TriKey wrong passphrases and
                          lockouts", "Donny AI ops commands", "NetSim live sessions"; rule "App security alert".
    App events from the   while connected to a FlowScope Network Analyzer 1.5+, the events those apps (and Bulwark)
      Network Analyzer    wrote on the server are indexed too (field via=flowscope-server). Events from this
                          computer are not indexed twice.
    Import                Splunk-compatible JSON: HEC events, Splunk search exports, JSON arrays

  Search language (Splunk-style)
    failed sshd                         words (word starts), * wildcards, "exact phrases"
    src_ip=203.0.113.* user!=root       field=value, field!=value, field>N, >=, <, <=
    (a OR b) AND NOT c                  AND is implied between terms
    earliest=-4h latest=now             or use the time picker (15 min ... 30 days, all time)
    | stats count dc(user) as users avg(bytes) by src_ip, host
    | top limit=10 dest_ip    | rare app    | sort -count    | head 20    | tail 5
    | table _time user src_ip  | fields - _raw  | dedup src_ip  | rename a AS b  | where count>5
    | timechart span=5m count by severity
  Timeline histogram (click a bar to zoom), field sidebar (double-click a value to add it, right-click
  for top / rare / over time), event detail, saved searches, drill-down from stats rows.

  Correlation rules (Rules tab: on / off, severity, threshold, window, quiet period)
    New device on the network, Watched or untrusted device activity, Many failed SSH logins
    (5 in 300 s from one address), Repeated sudo / login failures, Port scan detected (15 ports in
    60 s from one address, inbound connections or firewall log lines, or outbound to one host),
    Traffic spike (4x the moving average and over 2 MB/s), Critical log message, FlowScope server
    threat, Bulwark endpoint alert (a threat found, quarantined or still running, a program stopped,
    blocked or denied, a program frozen waiting for approval, a new or changed startup item). Plus "Alert on this": any saved search with a count threshold over a time window.
    Alerts appear in the Alerts tab (acknowledge / reopen / search related), as desktop
    notifications, and as flowscope:alert events.

  Dashboard: events over time and panels (bar, donut, table) that each run their own search; add,
  edit or remove panels.

  Splunk HEC forwarding
    Sources & Forwarding > Splunk HEC forwarding: HEC URL (https://your-splunk:8088), token, optional
    index, source type and CA file. Test sends one event and shows the collector's answer. The token
    is stored in its own file (~/.config/flowscope-desktop/siem/hec-token, chmod 600), never in the
    settings file. TLS certificate verification is on by default; turning it off shows a warning.
    Events are batched and retried with back-off if the collector is down.
  Syslog output: RFC 5424 over UDP or TCP to any syslog server or collector.

  This is a SIEM built into FlowScope; it is not Splunk and does not use Splunk software. "Splunk HEC
  forwarding" sends events to your own Splunk server.


5. Router access (from this computer, no server needed)
-------------------------------------------------------
The Router view (Ctrl+3 in flowscope-devices) reads your router's settings and changes them for you:
Overview (model, firmware, uptime, WAN and LAN, interfaces), Clients & DHCP (leases and
reservations), DNS, Wi-Fi, Firewall, Port forwards, Blocked, Changes & rollback, and Audit log.

  Router types:
    Cisco IOS / IOS-XE over SSH   read and change: block / unblock IP addresses (ACL), DHCP
                                  reservations (add / change / remove), DNS servers handed to devices,
                                  port forwards (static NAT), firewall rules (ACL entries)
    UPnP Internet Gateway Device  read and change port forwards only (most home routers, if UPnP is on)
    SNMP v2c                      read only (interfaces, addresses, ARP table, uptime)
    TP-Link / Xfinity web admin   detect only: identifies the router and links to its admin page;
                                  FlowScope does not change settings through these web pages
  Wi-Fi name / password and blocking by MAC are not changed by any of these: Cisco IOS routers do
  not run Wi-Fi, so manage it on the access point, and "Block by MAC" on a Cisco router looks up
  the device's current IP and blocks that instead (it tells you so in the plan).

  Credentials:
    * You type the address, username and password yourself. Nothing is pre-filled, guessed or shipped
      with the app, and the fields are cleared after connecting.
    * Remember password: "This session only" (default; asked again next start), "System keyring"
      (KDE Wallet / GNOME Keyring / Windows Credential Manager, when available), or "Encrypted file"
      (scrypt + AES, protected by a passphrase you choose, chmod 600). Never stored in plain text.
    * SSH host keys are pinned the first time (shown under Connect). If the key changes later,
      FlowScope refuses to connect and tells you.

  Every change, the same way, every time:
    1. Plan: the exact commands or API calls, before vs after, and the rollback steps. Nothing has
       been sent yet.
    2. Confirm: you click Confirm. Anything that opens a port to the internet shows a red warning and
       needs its own tick box before Confirm works. Plans expire after 15 minutes and run only once.
    3. FlowScope reads the router again and stops if anything changed since the plan.
    4. Backup of the current configuration (router/backups, chmod 600).
    5. Apply, then read back and verify the result matches the plan. Only then is it saved on the
       router (write memory on Cisco). If verify fails nothing is saved and Roll back is offered.
    6. Rollback stays available in Changes & rollback; it is its own plan and also needs Confirm.
    7. Audit log: every plan, confirm, backup, apply, verify, save, cancel and rollback is appended to
       router/audit.jsonl (chmod 600, passwords redacted) and sent to the SIEM as
       sourcetype=flowscope:router. Export CSV from the Audit log tab.
  No change is ever made automatically or because of an alert.

  Files: ~/.config/flowscope-desktop/router/ (routers.json without secrets, audit.jsonl, changes.json,
  backups/, known_hosts, credentials.enc when you choose the encrypted file).


6. Logs from other devices (SIEM > Sources & Forwarding and Remote devices)
---------------------------------------------------------------------------
By default the SIEM reads only the computer it runs on. To see logs from your Fedora server, Raspberry
Pi, Windows PCs and network gear in the same searches, dashboards and alerts, use either (or both):

  A. Syslog receiver (devices send to FlowScope)
     Sources & Forwarding > "Receive logs from other devices (syslog)". OFF until you turn it on.
       * Listen on:  pick one address: 127.0.0.1 (this computer only), a LAN address, or this
         computer's Tailscale address (recommended: traffic stays inside your tailnet).
         "All addresses" is offered but shows a warning.
       * Port: default 5514 (needs no root). UDP and TCP; RFC 3164 and RFC 5424 are both understood,
         with newline or octet-counting framing on TCP. Optional TLS on its own port (default 6514):
         pick a certificate and key, or click Create certificate (key file is chmod 600).
       * Allowed senders: addresses or networks (100.64.0.20, 192.168.1.0/24). Empty means any device
         that can reach the port; the app shows a warning. Refused senders are counted and listed.
       * Apply starts / restarts / stops it. Status shows each listener, bind errors in plain words
         (port in use, no such address, port below 1024 needs root), and counts. It starts again at launch
         only if you left it on.
     Each message becomes an event whose host is the device's own name (or its address when the message
     has none, e.g. Cisco without a hostname) and which keeps sender_ip, facility, severity, app, pid and
     transport as fields. So host=fedora, via=syslog, sender_ip=100.90.12.34 all work in Search, the field
     sidebar, Dashboard panels and saved-search alerts.

  B. Pull over SSH (FlowScope reads the device's journal)
     Remote devices > "Pull logs over SSH". OFF until you turn it on and add a device. You type the host,
     user and the private key file you want to use. FlowScope runs only
         journalctl -o json --no-pager [-p N] -n COUNT (--after-cursor 'POSITION' | --since=-1h)
     (any other command is refused in code), over a key-only login with the device's host key checked:
     click Verify host key, compare the fingerprint with the device's, then trust it. A changed key
     stops the pull. It remembers its position on this computer, so nothing is written on the device
     (that is why it does not use journalctl --cursor-file, which writes a file there). The login user
     needs to read the journal: member of systemd-journal (or adm). Passphrase-protected keys must be
     loaded into ssh-agent. Interval: 15 seconds or more (default 60).

  Devices sending logs (Remote devices tab): one row per device with address, how it arrives (syslog
  UDP / TCP / TLS or SSH pull), message count, first seen, last message and latest message. Double-click
  or right-click > Search this device's events runs host=<name>. Silent devices show "quiet" after 5
  minutes and "silent" after an hour.

  Alerts name their device: "5 failed SSH logins from 203.0.113.45 on fedora", with a Host column in
  Alerts. Two devices with the same problem each raise their own alert.

  Noise filter (Rules tab): a short editable list of known-harmless messages that look serious. A match
  is stored at "low" or "info" (original severity kept in severity_original) so it never raises a
  critical-log alert. Built in: KDE lock screen "pam_unix(kde:auth): auth could not identify password"
  from kscreenlocker_greet. Add, edit, turn off, remove or restore the list; a rule needs at least one
  condition (program, text, device). Real critical logs still alert.

  Setup text for each device type is in the app (Remote devices > Set up a device) and below. FlowScope
  never connects to a device to apply it: you run it yourself, and lines that need sudo or administrator
  rights say so. Replace <FLOWSCOPE-IP> with this computer's Tailscale (tailscale ip -4) or LAN address;
  the app fills it in when you pick an address. Also open your firewall for the port only if something
  blocks it (also shown below).

  --- Linux: rsyslog (Fedora server, Raspberry Pi, Kali)  [needs sudo / administrator rights] ---
  Run on the device you want logs from

    # 1. Check rsyslog is installed (install only if the check says it is missing)
    systemctl is-active rsyslog || echo "rsyslog is not running"
    #    Fedora:           sudo dnf install -y rsyslog
    #    Debian / Pi / Kali: sudo apt install -y rsyslog

    # 2. Forward everything to FlowScope (RFC 5424, tcp, keeps a queue if FlowScope is closed)
    sudo tee /etc/rsyslog.d/90-flowscope.conf >/dev/null <<'EOF'
    *.* action(type="omfwd" target="<FLOWSCOPE-IP>" port="5514" protocol="tcp"
               template="RSYSLOG_SyslogProtocol23Format"
               action.resumeRetryCount="-1"
               queue.type="LinkedList" queue.size="20000" queue.filename="fwd_flowscope" queue.saveOnShutdown="on")
    EOF

    # 3. Check the file, then restart rsyslog
    sudo rsyslogd -N1
    sudo systemctl restart rsyslog

    # 4. Send a test line (should appear in FlowScope > SIEM > Remote devices within a few seconds)
    logger "FlowScope test from $(hostname)"

    # To undo:  sudo rm /etc/rsyslog.d/90-flowscope.conf && sudo systemctl restart rsyslog

  --- Linux: systemd-journald only (no rsyslog)  [needs sudo / administrator rights] ---
  Run on the device you want logs from

    # journald cannot send syslog by itself, and systemd-journal-upload speaks a different protocol (to systemd-journal-remote),
    # which FlowScope does not receive. Two ways to get journal-only machines into FlowScope:
    #
    # A) Install rsyslog and let journald hand it the messages (then use the rsyslog entry above):
    #      Fedora:  sudo dnf install -y rsyslog        Debian / Pi / Kali:  sudo apt install -y rsyslog
    sudo mkdir -p /etc/systemd/journald.conf.d
    sudo tee /etc/systemd/journald.conf.d/90-flowscope.conf >/dev/null <<'EOF'
    [Journal]
    ForwardToSyslog=yes
    EOF
    sudo systemctl restart systemd-journald

    # B) No changes on the device at all: add it under "Pull over SSH" in FlowScope (read-only journalctl, key login).
    #    The user you log in as needs to read the journal:  sudo usermod -aG systemd-journal <user>   (log out and in again)
    #
    # To undo A:  sudo rm /etc/systemd/journald.conf.d/90-flowscope.conf && sudo systemctl restart systemd-journald

  --- Linux: rsyslog over TLS (encrypted, needs TLS turned on in FlowScope)  [needs sudo / administrator rights] ---
  Run on the device you want logs from

    # 1. Copy FlowScope's certificate to the device (FlowScope shows its path under Receive logs > TLS; copy it with scp or a USB stick)
    #    then:  sudo install -m 644 flowscope-receiver-cert.pem /etc/rsyslog.d/flowscope-ca.pem
    # 2. Install the TLS driver:   Fedora: sudo dnf install -y rsyslog-gnutls     Debian / Pi / Kali: sudo apt install -y rsyslog-gnutls
    # 3. Forward over TLS:
    sudo tee /etc/rsyslog.d/90-flowscope.conf >/dev/null <<'EOF'
    global(DefaultNetstreamDriver="gtls" DefaultNetstreamDriverCAFile="/etc/rsyslog.d/flowscope-ca.pem")
    *.* action(type="omfwd" target="<FLOWSCOPE-IP>" port="6514" protocol="tcp"
               StreamDriver="gtls" StreamDriverMode="1" StreamDriverAuthMode="x509/name" StreamDriverPermittedPeers="<FLOWSCOPE-IP>"
               template="RSYSLOG_SyslogProtocol23Format" action.resumeRetryCount="-1"
               queue.type="LinkedList" queue.size="20000" queue.filename="fwd_flowscope" queue.saveOnShutdown="on")
    EOF
    sudo rsyslogd -N1 && sudo systemctl restart rsyslog
    # The certificate FlowScope creates names the address you typed when you created it; use the same address here.

  --- Windows: Event Log via NXLog Community Edition  [needs sudo / administrator rights] ---
  Run on the Windows device (Administrator needed to install NXLog and read the Security log)

    # Windows cannot send its Event Log as syslog by itself. NXLog Community Edition (free, nxlog.co) is a forwarder for this.
    # 1. Install NXLog CE (the .msi from nxlog.co/downloads).
    # 2. Replace C:\Program Files\nxlog\conf\nxlog.conf with the text below, then in an Administrator PowerShell:  Restart-Service nxlog
    #
    # --- nxlog.conf ---
    define ROOT     C:\Program Files\nxlog
    Moduledir       %ROOT%\modules
    CacheDir        %ROOT%\data
    Pidfile         %ROOT%\data\nxlog.pid
    SpoolDir        %ROOT%\data
    LogFile         %ROOT%\data\nxlog.log

    <Extension syslog>
        Module      xm_syslog
    </Extension>

    <Input eventlog>
        Module      im_msvistalog
        ReadFromLast TRUE
        Query       <QueryList><Query Id="0">\
                      <Select Path="Security">*</Select>\
                      <Select Path="System">*[System[(Level=1 or Level=2 or Level=3)]]</Select>\
                      <Select Path="Application">*[System[(Level=1 or Level=2 or Level=3)]]</Select>\
                    </Query></QueryList>
    </Input>

    <Output flowscope>
        Module      om_tcp
        Host        <FLOWSCOPE-IP>
        Port        5514
        Exec        to_syslog_ietf();
    </Output>

    <Route r1>
        Path        eventlog => flowscope
    </Route>
    # --- end ---
    # To undo: Stop-Service nxlog; uninstall NXLog from Apps & features.

  --- Cisco IOS / IOS-XE gateway or switch  [no sudo needed] ---
  Type on the device in configuration mode (it needs your enable / admin login on that device)

    configure terminal
     service timestamps log datetime msec
     logging host <FLOWSCOPE-IP> transport udp port 5514
     logging trap informational
     logging origin-id hostname
     ! optional: send from a specific interface so the source address stays the same
     ! logging source-interface <your LAN interface>
    end
    write memory

    ! Check it:   show logging | include Logging to
    ! To undo:    configure terminal / no logging host <FLOWSCOPE-IP> / end / write memory
    ! Older IOS without "transport udp port" can only send to UDP 514. Ports below 1024 need root on this computer, so either
    ! forward 514 to 5514 on the receiving computer (that needs sudo there) or send to a small relay that listens on 514.

  --- Other gear: OpenWrt, pfSense / OPNsense, Synology, UniFi, printers, cameras  [no sudo needed] ---
  In the device's own settings page

    Look for a setting called Remote syslog, Syslog server, Remote log host or Log server and enter:

        Server / host :  <FLOWSCOPE-IP>
        Port          :  5514
        Protocol      :  UDP or TCP   (RFC 5424 or RFC 3164 / "BSD" format, both work)

    OpenWrt:   System > System > Logging > External system log server = <FLOWSCOPE-IP>, port 5514, protocol UDP
    pfSense:   Status > System Logs > Settings > Enable Remote Logging, Remote log server = <FLOWSCOPE-IP>:5514
    OPNsense:  System > Settings > Logging > Targets > + (Transport UDP4, Hostname <FLOWSCOPE-IP>, Port 5514)
    Synology:  Log Center > Log Sending > Destination <FLOWSCOPE-IP>, port 5514, protocol UDP or TCP

  --- This computer's firewall (only if it blocks the port)  [needs sudo / administrator rights] ---
  Run on the computer that runs FlowScope, only if senders cannot connect

    # FlowScope listens on one port and does not change any firewall. Kali usually has no firewall enabled; if you use ufw:
    sudo ufw allow from <SENDER-IP> to any port 5514 proto tcp comment 'FlowScope syslog'
    # If you use nftables / firewalld instead:
    #   Fedora:  sudo firewall-cmd --add-rich-rule='rule family="ipv4" source address="<SENDER-IP>" port port="5514" protocol="tcp" accept'
    # To undo (ufw):  sudo ufw status numbered   then   sudo ufw delete <number>

    # Windows (Administrator PowerShell):
    New-NetFirewallRule -DisplayName "FlowScope syslog" -Direction Inbound -Protocol TCP -LocalPort 5514 -RemoteAddress <SENDER-IP> -Action Allow
    # To undo:  Remove-NetFirewallRule -DisplayName "FlowScope syslog"

    # Tailscale: if the receiver is bound to this computer's Tailscale address, devices on your tailnet can reach it without opening
    # anything to your LAN or the internet.

  --- Send one test message (any Linux or macOS shell)  [no sudo needed] ---
  Run on the device; no sudo needed

    # UDP
    logger -n <FLOWSCOPE-IP> -P 5514 -d "FlowScope test from $(hostname)"
    # TCP
    logger -n <FLOWSCOPE-IP> -P 5514 -T "FlowScope test from $(hostname)"
    # Without logger (bash):
    echo "<14>$(date '+%b %e %H:%M:%S') $(hostname) flowscope-test: hello" > /dev/udp/<FLOWSCOPE-IP>/5514

  Limits: systemd-journal-upload / systemd-journal-remote use a different protocol and are not
  received (use rsyslog or the SSH pull). Syslog over UDP has no delivery guarantee; use TCP where you
  can. A device's own clock is used only when within an hour of this computer's; otherwise the arrival
  time is used and the device's time is kept in msg_time. UDP and plain TCP are not encrypted: bind to a
  Tailscale address, use TLS, or keep it on a trusted LAN. Windows needs a forwarder (NXLog Community
  Edition) because it cannot send its Event Log as syslog itself.


7. Keeping CPU and heat low
---------------------------
  * Data refreshes only for the section you are looking at; health, devices and issues keep updating
    in the background at a slower rate.
  * Minimized or hidden in the tray: polling slows to the essentials and map animation stops.
  * Settings > Frame-rate cap (default 30 FPS), Refresh mode (adaptive / normal / eco) and
    Animations on/off. Eco doubles every refresh interval.
  * All network calls run on worker threads, so the window never freezes while the server is slow.


8. Server versions
------------------
  Works with FlowScope server 1.2 and 1.3. Sections that need 1.3.0 (Threats, Spikes, Routers,
  Analysis from capture, Agents / Task Manager, device identification evidence) show
  "Requires FlowScope server 1.3.0" on an older server instead of failing.


9. Safety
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
  * Connected Devices tools (ping, traceroute, port check, SSH, ...) show the exact command and run
    only when you click Run. Firewall rules are copied as text and never applied.
  * The SIEM only reads logs your user can already read; it never uses sudo. The Splunk HEC token
    is kept in a chmod 600 file and TLS verification is on by default.
  * Router access (section 5) talks only to the router address you type. Changes always go plan ->
    Confirm -> backup -> apply -> verify -> audit; opening a port needs a second confirmation.
  * The syslog receiver and SSH pull are off until you turn them on. The receiver listens only on the
    address you pick (default port 5514, no root), accepts only the senders you allow, and never
    sends anything back. SSH pull runs one fixed read-only journalctl command, with key login and a
    verified host key. FlowScope never configures another device; setup text is for you to run.
  * Nothing here needs sudo. Commands that do (packet capture rights on the server, system libraries)
    are shown for you to run yourself.


10. Troubleshooting
------------------
  * "Could not load the Qt platform plugin xcb": run the sudo apt line the installer printed
    (usually: sudo apt install -y libxcb-cursor0).
  * Blank or flickering window on Wayland: start with  QT_QPA_PLATFORM=xcb flowscope-desktop
  * "Offline" in the status bar: check that Tailscale is up on this computer and open
    Settings > Test connection.
  * Tray icon missing: the desktop has no system tray; alerts still appear inside the app.
  * Connected Devices shows "(not visible)" processes: see section 3, What needs more rights.
  * SIEM source shows "unavailable": that log is not readable by your user (for example the system
    journal without the adm group). Everything else keeps working.
  * Syslog receiver shows "already in use" or "no address": pick another port or one of the listed
    addresses. Ports below 1024 need root, so keep 1024 or higher (default 5514).
  * A device does not appear under Devices sending logs: check the Allowed senders list (refused senders
    are listed under the receiver status), that the device points at this computer's address and port, and
    this computer's firewall (Windows asks once the first time the receiver starts: allow Private networks).
  * SSH pull says "Host key not trusted yet": select the device and click Verify host key.
  * Splunk HEC test says "TLS certificate check failed": add your Splunk CA file in CA file.
  * Settings file: ~/.config/flowscope-desktop/config.json (Windows: %APPDATA%\FlowScope-Desktop).


11. Tests (optional)
-------------------
    python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
    QT_QPA_PLATFORM=offscreen .venv/bin/python -m pytest -q tests
    FLOWSCOPE_LIVE=https://your-server.your-tailnet.ts.net:8451 .venv/bin/python -m pytest -q tests/test_live.py   (read-only)


12. Message Board (people and devices on your tailnet)
------------------------------------------------------
  Where:  Message Board in the sidebar (group "Collaborate"), and the "Message Board" button in the Connected Devices window (Ctrl+4).
  What:   a live board where devices on your Tailscale network post and read messages as they arrive, direct messages between people,
          shared alerts and traffic, and user accounts with roles. Nothing runs until you start or join a board.

  How it is wired
    One computer HOSTS the board (Service & access > Mode > Host a board on this device). Other devices JOIN it:
      * a computer running FlowScope Desktop: Message Board > Service & access > Join a board on another device, enter the host's address
        (for example http://100.x.y.z:5516, or press "Find boards on the tailnet"), then your user name and password;
      * any other device (phone, tablet, a computer without FlowScope): open the same address in a web browser and sign in. No install, no sudo.
    The host listens only on 127.0.0.1 or this computer's Tailscale address (never every interface, port 5516 by default). Nothing is
    opened on your router and nothing is published to the internet. Every request must come from a device on your tailnet (optionally
    limited to an allowed-device list) and from a signed-in account. Traffic between tailnet devices is encrypted by Tailscale.

  First start (owner)
    Service & access > Host > enter a service name, your owner user name and a password of at least 10 characters > Create the service
    and start hosting. Passwords are stored only as salted scrypt hashes; sign-in tokens only as SHA-256 hashes; no password is saved
    by the joining app. Do not reuse a password from another account.

  The board
    Every message shows the person, the device name, its Tailscale address and the time. New messages appear without refreshing
    (pushed over a live connection; the browser page falls back to short polling if the live connection drops). The Devices list shows
    every device from "tailscale status" with whether it is on the board (hosting, FlowScope or browser), online but not on the board,
    or offline. History is kept in ~/.config/flowscope-desktop/board (Windows: %APPDATA%\FlowScope-Desktop\board) and can be exported
    or cleared there; clearing does not delete other devices' copies.

  Roles
    Owner          created the service. Can do everything: add and remove people, make someone an administrator or a regular user,
                   restrict people, and choose what is shared. Cannot be restricted or removed.
    Administrator  adds regular users, restricts or un-restricts them, changes their limits, resets their password and removes their
                   access. Sees shared alerts and traffic when sharing is on. Cannot change the owner or other administrators and
                   cannot create administrators.
    Regular user   reads and posts on the board, sends direct messages and sees shared alerts and traffic if the owner allows it.
    Restricted     a regular user an administrator has restricted: no shared alerts or traffic, board is read only, direct messages
                   to administrators only. Limits can also be set one by one: board (read and post / read only / no access), direct
                   messages (anyone / administrators only / none), and whether the person is allowed to see alerts or traffic.
    New users get a temporary password and must choose their own on first sign-in. Removing a user signs them out immediately.

  Direct messages
    Private between two people. Nobody else, including the owner, can read them in the app. Stored on the host and on each person's
    computer. They follow the limits above.

  Sharing alerts and traffic
    Off until the owner turns it on (Service & access > Sharing alerts and traffic). The owner picks, separately for alerts and for
    traffic, who may see it: nobody, administrators only, selected users, or everyone (restricted users never see it). Alerts can be
    limited to a lowest severity; traffic can be totals and protocols only, or also the busiest devices.
    Only a short summary leaves your computer: alert time, severity, title, detail and device; traffic counts, protocol counts and (if
    chosen) device name, address, connections and bytes. No packet contents, process names, user names or passwords. "Preview what others
    would see" shows exactly that. Turning sharing off deletes the shared copy at once. The data is read from your SIEM alerts and from
    Connected Devices (open Connected Devices once so there is a snapshot to share) and updates every few seconds.

  Limits
    * Other devices must run FlowScope Desktop or open the board page in a browser; there is no way to message a device that does neither.
    * The board is only reachable while the hosting computer is on, signed in to Tailscale and running FlowScope with the board started.
    * Plain HTTP over Tailscale (already encrypted by Tailscale). Do not publish the port with Tailscale Funnel or a router port forward.
    * If this computer's firewall blocks port 5516 you may need to allow it for your tailnet yourself (administrator rights).
    * The device named on a message is the one the connection came from. If a device reaches the host through a subnet router or
      Tailscale's userspace mode, it may appear as the router or as this computer.
    * Not tried on real Tailscale devices: it was tested with simulated devices and people on one computer.

13. Changes
-----------
  1.11.0 NetSim, TriKey Vault and Donny AI events in the SIEM (followed files, sourcetype=netsim / trikey /
         donnyai, rule "App security alert", four saved searches and an "Events by app" panel), and App Events from a
         FlowScope Network Analyzer 1.5+ server. Each app can be switched off under SIEM > Settings > Data sources.
  1.10.0 Bulwark Endpoint Security events in the SIEM: the Bulwark event file is followed automatically when it
         exists (sourcetype=bulwark, app=bulwark), "Bulwark endpoint alert" rule, "Bulwark security events" saved
         search, and syslog from Bulwark on other computers is tagged the same way. Can be turned off in Sources.
  1.9.0  Message Board: live board for devices on your Tailscale network (push, with a browser page for devices that do not run
         FlowScope), direct messages, user accounts with owner / administrator / regular user roles and restrictions, and optional
         sharing of alerts and traffic that stays off until the owner turns it on. Also in the Connected Devices window (Ctrl+4).
  1.8.0  SIEM collects logs from other devices: inbound syslog receiver (RFC 3164 / 5424, UDP, TCP and
         optional TLS, default port 5514, off by default, bind address and sender allowlist), Devices
         sending logs view, read-only SSH pull of a device's journal with host key checking, copy-ready
         setup text for Linux (rsyslog, journald), Windows (NXLog) and Cisco / other network gear.
         Alerts now name the device they came from (host column, "on <host>" in the title). New noise
         filter list in Rules; the KDE lock screen message no longer raises a critical-log alert.
  1.7.0  Device details with Overview, Addresses & names, Connections (bytes and packets in / out),
         Processes, DNS lookups, SIEM, History, Router and Notes tabs; traffic sparkline, presence
         time, OS guess with reasons, change history; richer side panel. New Router view: Cisco
         IOS / IOS-XE (SSH) read and change, UPnP IGD port forwards, SNMP v2c read only, TP-Link /
         Xfinity detect; block / unblock from the device right-click menu; DHCP reservations, DNS,
         port forwards and firewall rules with plan -> Confirm -> backup -> verify -> rollback and
         an audit log; credentials in the system keyring or an encrypted file, never plain text.
  1.6.0  Connected Devices: full right-click menu with submenus (details, flows, Show in SIEM, Copy,
         Label: alias / tags / notes / trust, Tools that run only on click with the exact command
         shown, export, firewall rule text, forget), on the table, the map and connection rows; Trust
         and Tags columns. New SIEM: local full-text event store, Splunk-style search with stats /
         top / rare / sort / head / table / dedup / timechart, timeline, field sidebar, saved
         searches, correlation rules with notifications, dashboard, Splunk HEC forwarding, syslog
         output, Splunk JSON import. Devices window gains a SIEM view.
  1.5.0  Connected Devices: local passive discovery in its own window.
