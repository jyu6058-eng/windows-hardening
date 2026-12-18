# =============================================================================
# Example configuration for Invoke-WindowsHardening.ps1 (v2.1)
# Usage:
#   Copy-Item .\policy.example.psd1 .\my-host.psd1
#   .\Invoke-WindowsHardening.ps1 -Config .\my-host.psd1 -DryRun
#   .\Invoke-WindowsHardening.ps1 -Config .\my-host.psd1 -Apply
# =============================================================================
@{
    # 'RealEnv' (production-safe defaults) or 'Competition' (CyberPatriot scoring mode)
    Profile                   = 'RealEnv'

    # Required services whose inbound Windows Firewall groups should be pre-enabled before
    # setting DefaultInboundAction = Block. Valid keywords:
    #   rdp, iis, web, http, https, ftp, smb, fileshare, dns, dhcp, ad, winrm
    CriticalServices          = @('rdp')

    # Real-environment compatibility & access switches (all default to $false for safety)
    StrictSmbEncryption       = $false   # Set $true only if zero SMB 2.x / Linux / scanner clients exist
    BlockWorkgroupRemoteAdmin = $false   # Set $true to enforce LocalAccountTokenFilterPolicy=0 on workgroup hosts
    AllowLegacyKerberosRc4    = $false   # Set $true only if legacy RC4 Kerberos trusts require compatibility

    # Opt-in remediation & optional hardening switches
    RemediatePersistence      = $false   # Set $true to remediate Winlogon/IFEO/NetSh/PrintMonitor/Service hijacks (logs evidence first)
    SkipFeatures              = $false
    SkipUserFlags             = $false
    KeepServices              = $false
    ExploitProtection         = $false   # Opt-in system DEP/CFG/SEHOP/ASLR (test legacy apps first)
    AllDomainGpos             = $false   # DC only: default updates Default Domain Policy & Default DC Policy only
}
