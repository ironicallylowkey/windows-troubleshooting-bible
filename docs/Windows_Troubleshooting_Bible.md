# Windows Troubleshooting Bible — Deep Dive (Paul Edition)

*A field manual for Help Desk, Analysts, and Power Users. Built for real-world speed, clarity, and repeatability.*

---

## 0) How to Use This Manual
- **Scan the section headers**, jump to the area matching the symptom.
- **Follow the checklists** top-to-bottom; they’re ordered by speed/impact.
- **Use the labs** to practice when you’re not under pressure.
- **Copy/paste snippets** inside code blocks; they’re safe defaults.
- When in doubt: **collect facts first, touch the system second.**

> Golden Rule: *Don’t guess. Verify.*

---

## 1) Troubleshooting Mindset (Tier‑1 → Tier‑3)

### 1.1 Intake Script (60–90 seconds)
- **When** did it start? After an update/install/power event?
- **Where** does it happen? (Only at home? Only on VPN? Only on Wi‑Fi?)
- **What** exactly breaks? (App name + version; error code + screenshot.)
- **Who** else is affected? (Single user vs. cohort = scope.)
- **Repro**: “Show me. Let’s do it together.”

### 1.2 Isolate the Layer
- **Hardware** (disk/RAM/thermals/power)
- **OS** (services, drivers, updates, corruption)
- **Network** (NIC, DNS/DHCP/VPN/proxy)
- **App** (profiles, add‑ins, dependencies)

### 1.3 Evidence Pack to Collect (before changes)
- `msinfo32` → File → Save
- `eventvwr.msc` → export last 24h System + Application
- `Get-ComputerInfo` and `Get-HotFix` (PowerShell)
- Screenshots of errors; exact timestamps

---

## 2) Slowness & Performance (Boot/App/General Lag)

### 2.1 Quick Triage (5 minutes)
1) **Task Manager** (Ctrl+Shift+Esc) → Processes + Performance
- CPU pegged? Which process? (sort descending)
- Memory > 85%? Which app leaks?
- Disk 100%? Often Windows Update / OneDrive / AV / Superfetch.
- GPU high for no reason? Check browser acceleration/games.

2) **Startup** → Disable non‑critical entries
- Task Manager → Startup tab → disable chatty updaters (Teams auto‑start, game launchers, Adobe helpers, etc.)

3) **Storage health & space**
- `Win + R` → `cleanmgr` (or Settings → System → Storage Sense)
- Keep **>15% free** on system drive.
- Check SMART/health: `wmic diskdrive get status` (quick), or use vendor tool/CrystalDiskInfo.

### 2.2 Deep Dive Tools
- **Resource Monitor** (`resmon`) → Disk tab → sort by *Total (B/sec)* → find who is thrashing.
- **Process Explorer** (Sysinternals): right‑click process → Properties → Threads; verify signatures.
- **ProcMon** (Sysinternals): capture file/registry events around lag (use filters; avoid over‑capture).
- **WPR/WPA** (Windows Performance Recorder/Analyzer): record “General"); analyze CPU/Disk I/O hot spots.

### 2.3 Known Patterns & Fixes
- **Disk 100% with `Service Host: SysMain` (Superfetch)** → set service to *Automatic (Delayed Start)* (usually helps) or *Disabled* on HDD‑only legacy systems.
- **OneDrive syncing storm** → pause OneDrive 2 hours; check for duplicate trees/junction loops; exclude large temp folders.
- **Third‑party AV overlap** → keep only one AV. Uninstall leftovers with vendor cleanup tools.
- **Browser bloat** → disable extensions; hardware acceleration off; test new profile.
- **Thermal throttling** → check temps (HWInfo64); clean vents; update BIOS; set Balanced power plan.

### 2.4 PowerShell Snippets
```powershell
# Top 10 processes by working set
Get-Process | Sort-Object -Property WorkingSet -Descending | Select-Object -First 10 Name,CPU,PM,WS

# Startup entries (registry + startup folders)
Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, Location

# Quick disk queue + active time via perf counters
Get-Counter -Counter '\PhysicalDisk(_Total)\% Disk Time','\PhysicalDisk(_Total)\Avg. Disk Queue Length' -SampleInterval 1 -MaxSamples 10
```

### 2.5 Lab: Find the Real Hog
- Start **WPR** → “General” profile → 60 seconds capture while issue occurs.
- Open **WPA** → CPU Usage (by process), Disk Usage (by file) → name the top offenders; uninstall/patch/configure.

---

## 3) Application Troubleshooting (Office, Legacy Apps, Installers)

### 3.1 Universal Flow
1) **Repro & error code** (get exact text/screenshot)
2) **Run as Admin / Safe Mode**
   - Office safe mode: `winword /safe`, `excel /safe`, `outlook /safe`
3) **Profile/Data reset**
   - AppData: `%appdata%`, `%localappdata%` → rename app folders
4) **Dependencies** (VC++ Redistribs, .NET, Java)
5) **Repair/Reset**
   - Settings → Apps → *App* → Advanced options → Repair/Reset
6) **Reinstall** cleanly (remove leftovers, reboot)

### 3.2 Office Specifics
- **Outlook**
  - New profile: `control mlcfg32.cpl` or `outlook.exe /profiles`
  - `.OST` rebuild: close Outlook → delete/rebuild profile
  - Add‑ins: COM Add‑ins → uncheck; check **LoadBehavior** registry (1=unloaded, 3=load at startup)
  - Logs: `C:\Users\%username%\AppData\Local\Temp` (search for `Outlook*.log`), Event Viewer → Application
- **Excel**
  - COM add‑ins causing startup crash → disable all; add back one‑by‑one
  - Smart View/Oracle add‑ins (common): ensure 64‑bit/32‑bit match, install prerequisites, check `LoadBehavior`
- **Click‑to‑Run Service** must be running for M365 apps

### 3.3 Install/Uninstall Problems
- **MSI logging**: `msiexec /i app.msi /L*V C:\Temp\install.log`
- **Side‑by‑Side (SxS) errors**: install VC++ packages (x86 & x64)
- **Stuck in “another installation in progress”**: stop `msiserver`; clear `C:\Windows\Temp` & `%temp%`

### 3.4 Rights‑Protected Email (.rpmsg) / AIP
- To open `.rpmsg`: use **Outlook desktop** signed into the entitled account or **AIP Viewer**; enable **IRM** services. Browsers will download the file but won’t open it directly.

### 3.5 OneNote/OneDrive Path Confusion
- Internet shortcut behavior means you grabbed a **link**, not the local notebook.
- Use OneNote → *File → Info → Open Backups*; move/copy notebook into OneDrive the right way.
- To get a writable local copy: OneNote Desktop → *File → Save As* → local path.

### 3.6 SCCM/Software Center App Deployments
- Ensure **ccmexec** (SMS Agent Host) running
- Logs at `C:\Windows\CCM\Logs`:
  - `AppDiscovery.log`, `AppEnforce.log`, `CAS.log`, `ContentTransferManager.log`, `ExecMgr.log`
- Boundary groups correct? Client assigned to correct site?
- Quick repair: `ccmrepair`

---

## 4) Networking & Connectivity (Wi‑Fi/Ethernet/VPN/DNS)

### 4.1 Quick Wins
- Airplane mode off; Wi‑Fi on; cable seated
- `ipconfig /release` → `ipconfig /renew`
- DNS flush: `ipconfig /flushdns`
- Reset stack (last resort):
```cmd
netsh int ip reset
netsh winsock reset
shutdown /r /t 0
```

### 4.2 Prove It’s DNS vs Connectivity
```cmd
ping 8.8.8.8     :: raw network
ping www.microsoft.com  :: DNS resolution
nslookup www.microsoft.com
tracert www.microsoft.com
```
- DNS works if `nslookup` resolves; if `ping 8.8.8.8` fails, it’s connectivity/gateway.

### 4.3 Wi‑Fi Deep Dive
- Generate WLAN report: `netsh wlan show wlanreport` → opens HTML with connection failures
- Check band/PHY: `netsh wlan show interfaces` (are you stuck on 2.4 GHz?)
- Driver version vs OEM site (Intel/Realtek) — Windows Update may be old

### 4.4 VPN/Proxy/Zscaler Gotchas
- Disable VPN test; if works, it’s split‑tunnel/DNS policy
- Internet Options → Connections → LAN → **uncheck** stale proxy; check PAC URL
- Zscaler components (ZIA/ZPA/ZDX): confirm trust state, service running; collect Zscaler logs for TAC

### 4.5 PowerShell Net Digs
```powershell
# Quick gateway + DNS tester
Test-Connection (Get-NetRoute -DestinationPrefix '0.0.0.0/0').NextHop -Count 2
Resolve-DnsName microsoft.com -Server 8.8.8.8
Get-NetAdapter | Sort-Object Status, LinkSpeed | Format-Table -Auto
```

---

## 5) Crashes & BSODs (Stop Codes, Dumps, Drivers)

### 5.1 First Response
- Note stop code & driver mentioned
- Unplug new USB/peripherals; roll back *recent* drivers
- Boot **Safe Mode**: Shift + Restart → Troubleshoot → Advanced → Startup Settings

### 5.2 Repair Corruption
```cmd
sfc /scannow
DISM /Online /Cleanup-Image /RestoreHealth
```

### 5.3 RAM & Disk Checks
- Windows Memory Diagnostic → “Restart now”
- SMART & event IDs: 7/51/153 indicate storage issues

### 5.4 Analyze Minidumps
- Path: `C:\Windows\Minidump` / `C:\Windows\MEMORY.DMP`
- Install **WinDbg (Preview)** → File → Open Crash Dump → `!analyze -v`
- Look for **MODULE_NAME** & **Probably caused by**

### 5.5 Driver Verifier (use carefully)
```cmd
verifier /standard /all
# Reboot; trigger BSOD; analyze; then disable
verifier /reset
```

---

## 6) User Profiles & Login (Temp Profile, Missing Desktop)

### 6.1 The .BAK Trick
- Regedit → `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList`
- Find SID with `.bak`
  - If two SIDs exist (one with `.bak`), rename the current one with no suffix to `.old`, remove `.bak` from the correct one
  - Ensure `State=0`, `RefCount=0`
- Log off/on

### 6.2 Migrate Data Cleanly
- Copy from `C:\Users\OLD` → `C:\Users\NEW` (Documents, Desktop, Favorites, AppData\Local\Packages as needed)
- Avoid copying **NTUSER.DAT** (registry hive) unless you know why

### 6.3 Domain Profile Issues
- `whoami /user` to verify SID
- `gpresult /h C:\Temp\gp.html` → look for denied GPOs
- Time skew breaks Kerberos; sync time (`w32tm /resync`)

---

## 7) Printing & Peripherals

### 7.1 Reset Spooler Safely
```cmd
net stop spooler
DEL /Q /F C:\Windows\System32\spool\PRINTERS\*
net start spooler
```

### 7.2 Drivers & Ports
- Remove old print drivers: Print Management → All Drivers → remove package
- Recreate Standard TCP/IP port if stuck
- Event Viewer → Microsoft‑Windows‑PrintService/Operational for detailed errors

### 7.3 USB Ghosts & Driver Hell
- Device Manager → View → Show hidden devices → remove grayed devices
- Cleanup OEM drivers:
```cmd
pnputil /enum-drivers > C:\Temp\drivers.txt
# Find old oemXX.inf entries (e.g., legacy Logitech camera)
pnputil /delete-driver oem42.inf /uninstall /force
```

---

## 8) Windows Update & Servicing (WSUS/SCCM/Standalone)

### 8.1 Fast Resets
- Troubleshooter: Settings → Windows Update → Troubleshoot
- Clear cache: delete `C:\Windows\SoftwareDistribution\Download` and `DataStore` (stop **wuauserv** first)

### 8.2 Force Scans
```cmd
usoclient startscan
usoclient startdownload
usoclient startinstall
```

### 8.3 Logs You Actually Need
- **CBS.log**: `C:\Windows\Logs\CBS\CBS.log`
- **DISM.log**: `C:\Windows\Logs\DISM\dism.log`
- **WindowsUpdate.log**: on Win10/11 generate via PowerShell:
```powershell
Get-WindowsUpdateLog -LogPath C:\Temp\WindowsUpdate.log
```

### 8.4 Servicing Stack & Feature Updates
- Install **Servicing Stack Update (SSU)** first if required
- For in‑place repair: run setup from latest ISO → *Keep apps & files*

---

## 9) Security & Malware Remediation

### 9.1 Safe Cleanup Flow
1) **Network off** (prevent C2 traffic)
2) Boot **Safe Mode with Networking**
3) **Microsoft Defender Offline** scan
4) Secondary scan: Malwarebytes/HitmanPro
5) Remove suspicious startup entries with **Autoruns** (Logon, Scheduled Tasks, Services, Drivers, WMI)
6) Reset browsers (extensions/homepage/search)

### 9.2 Persistence Spots (check all)
- `HKCU/HKLM\Software\Microsoft\Windows\CurrentVersion\Run(Once)`
- `HKLM\System\CurrentControlSet\Services` (Type=1 drivers)
- Scheduled Tasks (`schtasks /query /fo LIST /v`)
- WMI Event Consumers (Autoruns → WMI tab)

### 9.3 Network Sanity
- Hosts file: `C:\Windows\System32\drivers\etc\hosts`
- Proxies: Internet Options & `netsh winhttp show proxy`
- Unexpected listeners: `netstat -ano` → map PID to process

---

## 10) Advanced Toolkit (Sysinternals, Perf, ETW)

### 10.1 Sysinternals Core
- **Process Explorer**: verify signatures; check threads & handles; VirusTotal integration
- **Process Monitor**: filter by Process Name + Result ≠ SUCCESS; capture around failures
- **Autoruns**: go tab by tab; hide Microsoft entries to spot third‑party
- **TCPView**: who’s talking to the internet
- **PsExec**: remote cmd admin (`psexec \\host -s cmd`)

### 10.2 Performance Tooling
- **Reliability Monitor** (`perfmon /rel`) for crash timelines
- **Performance Monitor** counters
  - CPU: `\Processor(_Total)\% Processor Time`
  - Disk: `\PhysicalDisk(_Total)\Avg. Disk Queue Length`
  - Memory: `\Memory\Available MBytes`
- **WPR/WPA**: ETW collection → flame graphs for CPU/Disk/Memory

### 10.3 Example ProcMon Recipe (App can’t save file)
- Filter: `Process Name is app.exe` AND (`Operation is CreateFile`)
- Repro error; look for **ACCESS DENIED**
- Fix permissions / adjust AV / unblock path

---

## 11) Special Cases You’ll See Often

### 11.1 Memory Integrity (HVCI) Won’t Enable (Windows 11)
- Windows Security → Device Security → Core Isolation → Memory integrity → errors show **incompatible drivers**
- Remove/Update flagged drivers
```cmd
pnputil /enum-drivers | findstr /i "logitech intel amd tap"  
# remove old versions
pnputil /delete-driver oem##.inf /uninstall /force
```
- Reboot, enable again. If still blocked, check **Autoruns → Drivers** for legacy kernel drivers.

### 11.2 “Side‑by‑Side configuration is incorrect”
- Install **VC++ Redistributables** (x86 & x64 for 2005→2022)
- Check `sxstrace.exe` to inspect manifest errors

### 11.3 “Access Denied” Opening Network Paths
- `whoami /groups` → confirm domain groups
- `net use * /delete` → clear bad cached creds
- `cmdkey /list` → remove stored creds; re‑map with correct user

### 11.4 RDP Fails (CredSSP/NLA)
- Ensure user in **Remote Desktop Users** on target
- Test disabling NLA (temporary): System Properties → Remote → uncheck NLA; re‑enable after fix
- Check `TermService` running; firewall rules for RDP open

### 11.5 Activation & Licensing Weirdness
```cmd
slmgr /dli
slmgr /xpr
slmgr /ato
```
- Ensure time/sync & DNS to KMS/activation servers

### 11.6 BitLocker Key & Recovery Prompts
- BIOS updates or TPM resets trigger recovery. Back up keys to Azure AD/AD DS/Account portal.

### 11.7 “File In Use / Locked” When Deleting
- Use **Handle.exe** (Sysinternals) or Process Explorer → Find handle (`Ctrl+F`) → close handle if safe

---

## 12) Documentation & Escalation

### 12.1 Ticket Template
- **Symptom** (user words) + **Scope** (one/many)
- **Timeline** (when, after what change)
- **Evidence** (logs, event IDs, screenshots)
- **Actions tried** (and results)
- **Root cause** (if found) + **Fix** + **Prevention**

### 12.2 When to Escalate
- Reproducible OS corruption you can’t repair
- Recurrent BSODs pointing at hardware
- Domain/AD, PKI, or network core config issues
- SCCM packaging/collections/boundary problems needing infra access

---

## 13) Copy‑Paste Cheat Sheet (Daily Use)

```cmd
:: Health
sfc /scannow
DISM /Online /Cleanup-Image /RestoreHealth

:: Network
ipconfig /flushdns
ipconfig /release && ipconfig /renew
netsh int ip reset && netsh winsock reset

:: Drivers & Devices
pnputil /enum-drivers
pnputil /delete-driver oem##.inf /uninstall /force

:: Updates & Logs
usoclient startscan
Get-WindowsUpdateLog -LogPath C:\Temp\WindowsUpdate.log

:: Profiles
control mlcfg32.cpl   :: Outlook profiles
regedit               :: ProfileList .bak fix

:: Printing
net stop spooler && DEL /Q /F C:\Windows\System32\spool\PRINTERS\* && net start spooler

:: GPO
gpupdate /force
"%SystemRoot%\System32\gpresult.exe" /h C:\Temp\gp.html

:: System Info
msinfo32
wmic diskdrive get status
```

---

## 14) Practice Labs (Do These to Level Up)

**Lab A – Diagnose a Slow PC**
1) Create synthetic load (copy large file; start OneDrive sync).
2) Run `resmon`: find top file I/O; map process → folder.
3) Pause culprit (OneDrive/AV); re‑measure. Document delta.

**Lab B – Outlook Won’t Launch**
1) `outlook /safe`
2) Disable add‑ins; check `LoadBehavior`
3) New profile; rebuild OST; confirm startup time.

**Lab C – Wi‑Fi Drops**
1) `netsh wlan show wlanreport`
2) Update NIC driver from OEM
3) Lock AP to 5 GHz; test stability; record RSSI/SNR.

**Lab D – BSOD Investigation**
1) Trigger Driver Verifier (test box)
2) Analyze minidump with WinDbg; identify faulty driver
3) Roll back; confirm resolution.

---

## 15) Final Notes
- **Backups before boldness.** If you’re about to delete/clean/repair, snapshot/backup first.
- **Change one thing at a time.** Verify effect. Revert if it didn’t help.
- **Teach as you fix.** Users repeat what they understand.

*You got this. Save the evidence, trust the process, ship the fix.*
