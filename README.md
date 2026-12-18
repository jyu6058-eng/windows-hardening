# Windows Hardening — Zero-Setup Standalone Edition (`v2.1`)

Self-contained Windows 10, Windows 11, and Windows Server (2016/2019/2022/2025) hardening, verification, and rollback script.

**No prerequisites on a brand-new computer:** no Git, no `gh` CLI, no 7-Zip, no PowerShell Gallery modules, no `.psd1` files, and no GitHub sign-in required. Uses only built-in `curl.exe` and Windows PowerShell 5.1.

---

## Run on a Brand-New Windows Computer (Nothing Installed)

### Option 1: Interactive scorecard + menu (recommended)

Open **PowerShell as Administrator** (or regular PowerShell — it offers UAC elevation if you pick an apply or rollback step) and paste:

```powershell
curl.exe -fsSLo "$env:TEMP\Invoke-WindowsHardening.ps1" https://raw.githubusercontent.com/jyu6058-eng/windows-hardening/main/Invoke-WindowsHardening.ps1; powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\Invoke-WindowsHardening.ps1"
```

What happens when run with no switches:
1. Prints a **read-only security scorecard** first (**changes nothing**).
2. Prompts a safe numbered menu:
   - `[1]` **Dry-Run Preview** (shows every change; modifies nothing)
   - `[2]` **Apply Safe Real-Environment Baseline** (creates ACL-locked backup first)
   - `[3]` **Apply Real-Environment + Persistence & OpenSSH Hardening**
   - `[4]` **Apply CyberPatriot Competition Mode**
   - `[5]` **Rollback Latest Backup**
   - `[Q]` **Quit**

*(Non-interactive runs without `-Apply` default safely to `-DryRun` preview. On Windows Server 2016 or early Windows 10 builds without `curl.exe`, replace the download half with `[Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor 3072; Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/jyu6058-eng/windows-hardening/main/Invoke-WindowsHardening.ps1' -OutFile "$env:TEMP\Invoke-WindowsHardening.ps1"`.)*

---

### Option 2: Direct unattended commands

After downloading `$env:TEMP\Invoke-WindowsHardening.ps1` once (or chaining with `;`):

```powershell
# Download once
curl.exe -fsSLo "$env:TEMP\Invoke-WindowsHardening.ps1" https://raw.githubusercontent.com/jyu6058-eng/windows-hardening/main/Invoke-WindowsHardening.ps1

# Read-only scorecard (changes nothing)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\Invoke-WindowsHardening.ps1" -VerifyOnly

# Dry-Run preview (changes nothing)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\Invoke-WindowsHardening.ps1" -DryRun

# Apply safe real-environment hardening (preserve RDP firewall access if needed)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\Invoke-WindowsHardening.ps1" -Apply -CriticalServices rdp

# Apply hardening + persistence/OpenSSH cleanup
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\Invoke-WindowsHardening.ps1" -Apply -RemediatePersistence

# Roll back the most recent hardening run completely
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\Invoke-WindowsHardening.ps1" -Rollback Latest
```

---

### Option 3: Single-file offline / USB usage (no network on target PC)

Download [`Invoke-WindowsHardening.ps1`](Invoke-WindowsHardening.ps1) (and optionally [`Run-WindowsHardening.cmd`](Run-WindowsHardening.cmd) for double-click UAC elevation):

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Invoke-WindowsHardening.ps1 -VerifyOnly
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Invoke-WindowsHardening.ps1 -DryRun
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Invoke-WindowsHardening.ps1 -Apply
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Invoke-WindowsHardening.ps1 -Rollback Latest
```

---

## Real-Environment Safeguards Built In

| Area | Safe Real-Environment Default (`-Profile RealEnv`) | Opt-In / Competition Switch |
|---|---|---|
| **Backups & Rollback** | ACL-locked (`SYSTEM` + `Administrators` only) folder under `C:\ProgramData\WinDefense\Backups\<timestamp>` saving exact registry before-state (`reg-rollback.json`), `Registry.pol` copies (`pol-rollback.json`), `secedit`, `auditpol`, and firewall policy. | `-Rollback Latest` or `-Rollback <BackupDir>` |
| **Hostile-Image Safety** | Every OS tool (`secedit`, `auditpol`, `netsh`, `reg`, `sc`, `sfc`, `bcdedit`, `gpupdate`, `wevtutil`, `icacls`, `net`) called explicitly from `%SystemRoot%\System32`. Accessibility binaries are repaired via Windows Resource Protection (`sfc /scanfile`), never manual ownership/file replacement. | Always on |
| **Logon & Domain Safety** | Preserves existing non-broad service-account holders on `SeLockMemoryPrivilege` & `SeManageVolumePrivilege`; skips service/task accounts when normalizing password flags; DC GPO edits target PDC Emulator default policies (`Default Domain Policy` / `Default Domain Controllers Policy`). | `-Profile Competition`, `-AllDomainGpos` |
| **Workgroup UAC** | Preserves remote WinRM/WMI/admin-share management on standalone workgroup hosts unless strictly locked down. | `-BlockWorkgroupRemoteAdmin` |
| **SMB & Kerberos** | Disables SMBv1, requires SMB signing, enables SMB 3 encryption without immediately breaking SMB 2.x / Linux / printer clients (`RejectUnencryptedAccess = False`); leaves AES+RC4 compatibility on DCs unless hardened. | `-StrictSmbEncryption` |
| **Defender & ASR** | Enables Real-Time, Behavior, IOAV, Script, BlockAtFirstSeen, PUA, NetworkProtection, Cloud MAPS, Controlled Folder Access (`AuditMode`), 13 low-FP ASR rules in `Enabled` (covers LOLBin abuse/child-process blocking) + 3 high-friction ASR rules in `AuditMode`. Bare-name process exclusions and wildcards warn instead of deleting. | `-Profile Competition` |
| **Persistence & OpenSSH** | Opt-in cleanup of Winlogon/IFEO/NetSh/PrintMonitors/FailureCommand hijacks, `netsh portproxy`, OpenSSH `PermitEmptyPasswords` / `StrictModes` / `administrators_authorized_keys` ACLs. | `-RemediatePersistence` |
| **Audit Logs & Reboots** | Granular CIS/ACSCSC audit subcategories by locale-independent GUID (avoids WFP Packet Drop 5156/5157 log floods); `AUOptions = 3` (never auto-reboots servers). | Always on |

## Optional Configuration File

Everything works out of the box with **zero config files**. If you want declarative settings across a fleet or competition image, download [`policy.example.psd1`](policy.example.psd1) alongside the script and pass `-Config .\my-host.psd1`.
