# ==============================================================================
# HennyWare v7 - Roblox PC check toolkit (100% original, nothing downloaded)
# Made by sloppyhenny
# ==============================================================================

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Xaml
Add-Type -AssemblyName System.Windows.Forms

try {
    Add-Type -Namespace HennyWareNative -Name Dpi -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
    [void][HennyWareNative.Dpi]::SetProcessDPIAware()
} catch { }

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)


# ==============================================================================
# CHECKS (all original code, read-only, run inside the app window in V7)
# ==============================================================================

$ScriptInstall = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Roblox install + signature check ===" -ForegroundColor Magenta
$roots = @(
    "$env:LOCALAPPDATA\Roblox\Versions",
    "$env:ProgramFiles\Roblox\Versions",
    "${env:ProgramFiles(x86)}\Roblox\Versions"
) | Where-Object { Test-Path $_ }

if (-not $roots) { Write-Host 'No Roblox Versions folder found.' -ForegroundColor Yellow }

foreach ($r in $roots) {
    Write-Host "`nRoot: $r" -ForegroundColor Cyan
    foreach ($v in Get-ChildItem $r -Directory) {
        Write-Host ("  {0}  (modified {1})" -f $v.Name, $v.LastWriteTime)
        $flagged = 0
        foreach ($f in Get-ChildItem $v.FullName -Recurse -File -Include *.dll,*.exe) {
            $sig = Get-AuthenticodeSignature -LiteralPath $f.FullName
            $rel = $f.FullName.Replace($v.FullName, '.')
            if ($sig.Status -ne 'Valid') {
                $flagged++
                $hash = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
                Write-Host ("    [{0}] {1}" -f $sig.Status, $rel) -ForegroundColor Yellow
                Write-Host ("        SHA256 {0} | modified {1}" -f $hash, $f.LastWriteTime) -ForegroundColor DarkGray
            }
            elseif ($sig.SignerCertificate.Subject -notmatch 'Roblox|Microsoft') {
                $flagged++
                Write-Host ("    [Other signer] {0}" -f $rel) -ForegroundColor Yellow
                Write-Host ("        {0}" -f $sig.SignerCertificate.Subject) -ForegroundColor DarkGray
            }
        }
        if (-not $flagged) { Write-Host '    All binaries validly signed by Roblox/Microsoft.' -ForegroundColor Green }

        $ff = Join-Path $v.FullName 'ClientSettings\ClientAppSettings.json'
        if (Test-Path $ff) {
            Write-Host '    FastFlag file present (ClientAppSettings.json):' -ForegroundColor Yellow
            Get-Content $ff -Raw | Write-Host -ForegroundColor DarkGray
        }
    }
}

Write-Host "`nAlternative bootstrappers / mod folders:" -ForegroundColor Cyan
$found = $false
foreach ($p in @("$env:LOCALAPPDATA\Bloxstrap", "$env:LOCALAPPDATA\Fishstrap", "$env:LOCALAPPDATA\Voidstrap")) {
    if (Test-Path $p) { $found = $true; Write-Host "  Present: $p (legit tools, but ask about FastFlags/mods)" -ForegroundColor Yellow }
}
if (-not $found) { Write-Host '  None found.' -ForegroundColor Green }

Write-Host "`nNote: unsigned or odd files are indicators to review, not proof of cheating." -ForegroundColor DarkGray
'@

$ScriptModules = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: modules loaded in Roblox ===" -ForegroundColor Magenta
$procs = Get-Process -Name RobloxPlayerBeta, RobloxPlayerLauncher, RobloxStudioBeta
if (-not $procs) {
    Write-Host 'Roblox is not running. Join a game first, then run this again.' -ForegroundColor Yellow
    return
}
$trusted = @("$env:windir\*", "$env:ProgramFiles\*", "${env:ProgramFiles(x86)}\*", '*\Roblox\Versions\*')
foreach ($p in $procs) {
    Write-Host ("`n{0} (PID {1}) started {2}" -f $p.ProcessName, $p.Id, $p.StartTime) -ForegroundColor Cyan
    $mods = $null
    try { $mods = $p.Modules } catch {}
    if (-not $mods) { Write-Host '  Could not read modules. Run HennyWare as Administrator.' -ForegroundColor Red; continue }
    $count = 0
    foreach ($m in $mods) {
        $path = $m.FileName
        $sig  = Get-AuthenticodeSignature -LiteralPath $path
        $ok   = $false
        foreach ($t in $trusted) { if ($path -like $t) { $ok = $true; break } }
        if ($sig.Status -ne 'Valid' -or -not $ok) {
            $count++
            Write-Host ("  [{0}] {1}" -f $sig.Status, $path) -ForegroundColor Yellow
        }
    }
    if (-not $count) { Write-Host '  Nothing unusual: all modules signed and in trusted folders.' -ForegroundColor Green }
}
'@

$ScriptAccountReview = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: voluntary Discord + Roblox account review ===" -ForegroundColor Magenta
Write-Host 'This check does not read passwords, tokens, cookies, private messages, or hidden account databases.' -ForegroundColor Cyan
Write-Host 'Ask the computer owner for permission and have them operate the apps themselves.' -ForegroundColor Yellow
Write-Host "`nDISCORD REVIEW" -ForegroundColor Cyan
Write-Host '  1. Ask the owner to open Discord and show the account currently signed in.'
Write-Host '  2. If they choose, ask them to open the account switcher and disclose any accounts they want included.'
Write-Host '  3. Record only usernames/IDs they voluntarily show; do not request passwords, QR codes, backup codes, or tokens.'
Write-Host "`nROBLOX REVIEW" -ForegroundColor Cyan
Write-Host '  1. Ask the owner to open Roblox and show the account currently signed in.'
Write-Host '  2. If they choose, ask them to open the account switcher and disclose any accounts they want included.'
Write-Host '  3. Record only usernames/profile URLs they voluntarily show.'
Write-Host "`nLIMITATIONS" -ForegroundColor Cyan
Write-Host 'A local PC scan cannot prove every account a person owns or that multiple accounts belong to one person.'
Write-Host 'A shared device, old login, or cached app data is not proof of account ownership.'
Write-Host 'Do not treat refusal to disclose an account as evidence of wrongdoing.' -ForegroundColor DarkGray
'@

$ScriptSecurityBaseline = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Windows security baseline ===" -ForegroundColor Magenta
try {
    Get-MpComputerStatus | Select-Object AMServiceEnabled, AntivirusEnabled, RealTimeProtectionEnabled, BehaviorMonitorEnabled, IoavProtectionEnabled, NISEnabled, AntivirusSignatureLastUpdated | Format-List
} catch { Write-Host 'Microsoft Defender status unavailable.' -ForegroundColor Yellow }
try {
    Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction | Format-Table -AutoSize
} catch { Write-Host 'Firewall profile status unavailable.' -ForegroundColor Yellow }
try {
    $sb = Confirm-SecureBootUEFI
    Write-Host ("Secure Boot enabled: {0}" -f $sb)
} catch { Write-Host 'Secure Boot status unavailable on this system.' -ForegroundColor DarkGray }
try {
    Get-BitLockerVolume | Select-Object MountPoint, VolumeStatus, ProtectionStatus | Format-Table -AutoSize
} catch { Write-Host 'BitLocker status unavailable.' -ForegroundColor DarkGray }
Write-Host 'These are configuration indicators, not a malware verdict.' -ForegroundColor DarkGray
'@

$ScriptRemoteAccess = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: remote-access software + settings review ===" -ForegroundColor Magenta
$names = 'AnyDesk|TeamViewer|RustDesk|Chrome Remote Desktop|Remote Utilities|Splashtop|ScreenConnect|ConnectWise|VNC|Parsec'
Write-Host "`nInstalled applications matching remote-access names:" -ForegroundColor Cyan
$apps = Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
    Where-Object { $_.DisplayName -match $names } | Select-Object DisplayName, DisplayVersion, Publisher
if ($apps) { $apps | Format-Table -AutoSize } else { Write-Host 'No matching installed applications found.' -ForegroundColor Green }
Write-Host "`nRemote Desktop configuration:" -ForegroundColor Cyan
try {
    $v = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server').fDenyTSConnections
    Write-Host ("RDP connections allowed: {0}" -f ($v -eq 0))
} catch { Write-Host 'RDP configuration unavailable.' -ForegroundColor Yellow }
Get-Service TermService -ErrorAction SilentlyContinue | Select-Object Name, Status, StartType | Format-Table -AutoSize
Write-Host 'Installed remote-access software may be legitimate. Confirm with the device owner.' -ForegroundColor DarkGray
'@

$ScriptLocalAdmins = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: local accounts + administrators ===" -ForegroundColor Magenta
Write-Host 'Local user accounts:' -ForegroundColor Cyan
try { Get-LocalUser | Select-Object Name, Enabled, LastLogon, PasswordRequired | Format-Table -AutoSize } catch { Write-Host 'Local account inventory unavailable.' -ForegroundColor Yellow }
Write-Host "`nMembers of the local Administrators group:" -ForegroundColor Cyan
try { Get-LocalGroupMember -Group 'Administrators' | Select-Object Name, ObjectClass, PrincipalSource | Format-Table -AutoSize } catch { Write-Host 'Administrator group membership unavailable.' -ForegroundColor Yellow }
Write-Host 'Multiple accounts or administrators can be normal on shared/family PCs; verify with the owner.' -ForegroundColor DarkGray
'@

$ScriptLogs = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Roblox log review ===" -ForegroundColor Magenta
$logDir = "$env:LOCALAPPDATA\Roblox\logs"
if (-not (Test-Path $logDir)) { Write-Host 'No Roblox logs folder found (logs may have been cleared).' -ForegroundColor Yellow; return }

Write-Host "`nNewest log files (check for gaps or wiped history):" -ForegroundColor Cyan
Get-ChildItem $logDir -File | Sort-Object LastWriteTime -Descending | Select-Object -First 15 Name,
    @{ n = 'Modified'; e = { $_.LastWriteTime } }, @{ n = 'KB'; e = { [int]($_.Length / 1KB) } } | Format-Table -AutoSize

Write-Host 'Suspicious keyword hits:' -ForegroundColor Cyan
$kw = '(?i)synapse|krnl|fluxus|solara|\bxeno\b|jjsploit|script-?ware|celery|sirhurt|executor|injector|exploit|autoexec'
$hits = Select-String -Path "$logDir\*" -Pattern $kw | Select-Object -First 40
if ($hits) {
    foreach ($h in $hits) {
        $line = $h.Line.Trim()
        if ($line.Length -gt 160) { $line = $line.Substring(0, 160) }
        Write-Host ("  {0}:{1}  {2}" -f $h.Filename, $h.LineNumber, $line) -ForegroundColor Yellow
    }
} else { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nUser IDs seen in logs (best effort):" -ForegroundColor Cyan
$ids = Select-String -Path "$logDir\*" -Pattern '(?i)user_?id"?\s*[:=]\s*"?(\d{5,})' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } | Sort-Object -Unique | Select-Object -First 10
if ($ids) { $ids | ForEach-Object { Write-Host "  https://www.roblox.com/users/$_/profile" } } else { Write-Host '  None found.' }
'@

$ScriptExecutors = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: executor / injector leftover scan ===" -ForegroundColor Magenta
Write-Host 'Searching common folders (depth 4). This can take a minute...' -ForegroundColor DarkGray
$rx = '(?i)synapse|krnl|fluxus|solara|\bxeno\b|jjsploit|script-?ware|celery|sirhurt|\bevon\b|arceus|hydrogen|vegax|valex|trigon|wearedevs|executor|injector|\bexploit'
$roots = @(
    "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents",
    $env:LOCALAPPDATA, $env:APPDATA, $env:TEMP, $env:ProgramData, $env:USERPROFILE
) | Select-Object -Unique
$seen = @{}
foreach ($root in $roots) {
    if (-not (Test-Path $root)) { continue }
    Write-Host "  scanning $root" -ForegroundColor DarkGray
    Get-ChildItem -LiteralPath $root -Recurse -Depth 4 -Force | Where-Object {
        $_.Name -match $rx -and $_.FullName -notmatch '\\HennyWare\\'
    } | ForEach-Object {
        if (-not $seen.ContainsKey($_.FullName)) {
            $seen[$_.FullName] = $true
            Write-Host ("  {0}  ({1})" -f $_.FullName, $_.LastWriteTime) -ForegroundColor Yellow
        }
    }
}
if ($seen.Count -eq 0) { Write-Host "`nNothing matched." -ForegroundColor Green }
else { Write-Host ("`n{0} item(s) matched. Review each one, names can be false positives." -f $seen.Count) -ForegroundColor Cyan }
'@

$ScriptBam = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: recent executions (BAM) ===" -ForegroundColor Magenta
$base = 'HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings'
if (-not (Test-Path $base)) { $base = 'HKLM:\SYSTEM\CurrentControlSet\Services\bam\UserSettings' }
$rows = foreach ($sid in Get-ChildItem $base) {
    $key = Get-Item $sid.PSPath
    foreach ($n in $key.GetValueNames()) {
        $v = $key.GetValue($n)
        if ($v -is [byte[]] -and $v.Length -ge 8) {
            $t = $null
            try { $t = [DateTime]::FromFileTimeUtc([BitConverter]::ToInt64($v, 0)).ToLocalTime() } catch { continue }
            [pscustomobject]@{ Time = $t; Path = $n }
        }
    }
}
if (-not $rows) { Write-Host 'No BAM entries readable. Run HennyWare as Administrator.' -ForegroundColor Red; return }
$rows | Sort-Object Time -Descending | Select-Object -First 80 | Format-Table -AutoSize -Wrap
'@


# ==============================================================================
$ScriptPrefetch = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Prefetch history ===" -ForegroundColor Magenta
$ep  = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters').EnablePrefetcher
$svc = Get-Service SysMain
Write-Host ("EnablePrefetcher: {0}  (0 = disabled)" -f $ep)
Write-Host ("SysMain service : {0}" -f $svc.Status)
$files = @(Get-ChildItem "$env:windir\Prefetch" -Filter *.pf -Force)
if (-not $files) {
    Write-Host 'No prefetch files readable. Cleared, disabled, or not running as Administrator.' -ForegroundColor Red
    return
}
$oldest = ($files | Sort-Object CreationTime | Select-Object -First 1).CreationTime
Write-Host ("{0} prefetch files, oldest created {1}" -f $files.Count, $oldest)
if ($files.Count -lt 25) { Write-Host 'Very few entries for a used PC - prefetch may have been wiped.' -ForegroundColor Yellow }
Write-Host "`nMost recently run (newest first):" -ForegroundColor Cyan
$files | Sort-Object LastWriteTime -Descending | Select-Object -First 80 `
    @{ n = 'LastRun'; e = { $_.LastWriteTime } }, @{ n = 'Program'; e = { $_.Name -replace '-[0-9A-F]{8}\.pf$', '' } } |
    Format-Table -AutoSize
$rx = '(?i)synapse|krnl|fluxus|solara|xeno|jjsploit|script-?ware|celery|sirhurt|evon|arceus|hydrogen|vegax|valex|trigon|executor|injector|autohotkey|tinytask|autoclick'
$bad = $files | Where-Object { $_.Name -match $rx }
Write-Host 'Suspicious names:' -ForegroundColor Cyan
if ($bad) { $bad | ForEach-Object { Write-Host ("  {0}  last run {1}" -f $_.Name, $_.LastWriteTime) -ForegroundColor Yellow } }
else { Write-Host '  None.' -ForegroundColor Green }
'@

$ScriptUserAssist = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: UserAssist (programs launched from Explorer) ===" -ForegroundColor Magenta
function Rot13([string]$s) {
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $s.ToCharArray()) {
        $c = [int]$ch
        if ($c -ge 65 -and $c -le 90)      { [void]$sb.Append([char]((($c - 65 + 13) % 26) + 65)) }
        elseif ($c -ge 97 -and $c -le 122) { [void]$sb.Append([char]((($c - 97 + 13) % 26) + 97)) }
        else { [void]$sb.Append($ch) }
    }
    return $sb.ToString()
}
$base = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist'
$rows = foreach ($g in Get-ChildItem $base) {
    $cntPath = $g.PSPath + '\Count'
    if (-not (Test-Path $cntPath)) { continue }
    $k = Get-Item $cntPath
    foreach ($n in $k.GetValueNames()) {
        $v = $k.GetValue($n)
        if ($v -is [byte[]] -and $v.Length -ge 68) {
            $ft = [BitConverter]::ToInt64($v, 60)
            if ($ft -le 0) { continue }
            $t = $null
            try { $t = [DateTime]::FromFileTime($ft) } catch { continue }
            [pscustomobject]@{ LastRun = $t; Runs = [BitConverter]::ToUInt32($v, 4); Program = (Rot13 $n) }
        }
    }
}
if (-not $rows) { Write-Host 'No UserAssist data found (may have been cleared).' -ForegroundColor Red; return }
$rows | Sort-Object LastRun -Descending | Select-Object -First 80 | Format-Table -AutoSize -Wrap
'@

$ScriptTamper = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: log tamper + uptime check ===" -ForegroundColor Magenta
$os = Get-CimInstance Win32_OperatingSystem
Write-Host ("Windows installed : {0}" -f $os.InstallDate)
Write-Host ("Last boot         : {0}" -f $os.LastBootUpTime)
Write-Host ("Uptime            : {0:N1} hours" -f ((Get-Date) - $os.LastBootUpTime).TotalHours)

Write-Host "`nEvent log clears:" -ForegroundColor Cyan
$found = @()
$found += Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 1102 } -MaxEvents 10
$found += Get-WinEvent -FilterHashtable @{ LogName = 'System';   Id = 104 }  -MaxEvents 10
if ($found) {
    foreach ($e in ($found | Sort-Object TimeCreated -Descending)) {
        $line = ($e.Message -split "`n")[0]
        Write-Host ("  {0}  [{1} / {2}]  {3}" -f $e.TimeCreated, $e.LogName, $e.Id, $line) -ForegroundColor Yellow
    }
} else {
    Write-Host '  No clear events found (the Security log needs Administrator to read).' -ForegroundColor Green
}

Write-Host "`nOldest entry in each log (a very recent date on an old PC means it was wiped):" -ForegroundColor Cyan
foreach ($ln in 'System', 'Application', 'Microsoft-Windows-PowerShell/Operational') {
    $o = Get-WinEvent -LogName $ln -Oldest -MaxEvents 1
    if ($o) { Write-Host ("  {0,-45} {1}" -f $ln, $o.TimeCreated) }
}
'@

$ScriptRecent = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: recently opened files ===" -ForegroundColor Magenta
$dir = "$env:APPDATA\Microsoft\Windows\Recent"
$items = @(Get-ChildItem $dir -Filter *.lnk -Force)
if (-not $items) { Write-Host 'Recent folder is empty - it may have been cleared.' -ForegroundColor Yellow; return }
Write-Host ("{0} shortcuts. Folder last modified {1}" -f $items.Count, (Get-Item $dir).LastWriteTime)
$items | Sort-Object LastWriteTime -Descending | Select-Object -First 60 `
    @{ n = 'Opened'; e = { $_.LastWriteTime } }, @{ n = 'Item'; e = { $_.BaseName } } | Format-Table -AutoSize
'@

$ScriptUsn = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: USN journal - deleted program files ===" -ForegroundColor Magenta
$drive = $env:SystemDrive
Write-Host 'Journal info:' -ForegroundColor Cyan
fsutil usn queryjournal $drive
Write-Host "`nReading the journal. This needs Administrator and can take a few minutes..." -ForegroundColor DarkGray
$hits = fsutil usn readjournal $drive csv 2>$null | Where-Object {
    $_ -match 'delete' -and $_ -match '\.(exe|dll|bat|cmd|lua|ps1|zip|rar|7z|rbxm|rbxl)'
} | Select-Object -Last 60
if ($hits) {
    Write-Host "`nLast deleted program-type files (newest at the bottom):" -ForegroundColor Cyan
    foreach ($h in $hits) {
        $line = $h.Trim()
        if ($line.Length -gt 200) { $line = $line.Substring(0, 200) }
        Write-Host "  $line" -ForegroundColor Yellow
    }
} else {
    Write-Host 'No matching deletions found, or the journal could not be read (run as Administrator).' -ForegroundColor Green
}
'@

$ScriptRecycle = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Recycle Bin ===" -ForegroundColor Magenta
$bin = Join-Path $env:SystemDrive '$Recycle.Bin'
Get-ChildItem $bin -Force | ForEach-Object {
    Write-Host ("Bin folder {0} last modified {1}" -f $_.Name, $_.LastWriteTime) -ForegroundColor Cyan
}
$shell = New-Object -ComObject Shell.Application
$items = @($shell.NameSpace(0xA).Items())
if (-not $items) { Write-Host "`nRecycle Bin is empty. Compare the last-modified time above with when the check started." -ForegroundColor Yellow; return }
Write-Host ("`n{0} item(s) in the bin:" -f $items.Count) -ForegroundColor Cyan
$items | ForEach-Object {
    [pscustomobject]@{
        Deleted = $_.ExtendedProperty('System.Recycle.DateDeleted')
        Name    = $_.Name
        From    = $_.ExtendedProperty('System.Recycle.DeletedFrom')
    }
} | Sort-Object Deleted -Descending | Format-Table -AutoSize -Wrap
'@

$ScriptDownloads = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: recent program/script files (last 14 days) ===" -ForegroundColor Magenta
$cut  = (Get-Date).AddDays(-14)
$dirs = "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents", $env:TEMP
$files = Get-ChildItem -Path $dirs -Recurse -Depth 2 -Force -File | Where-Object {
    $_.LastWriteTime -gt $cut -and $_.Extension -match '^\.(exe|dll|msi|zip|rar|7z|bat|cmd|ps1|lua|rbxm|rbxl|jar)$'
} | Sort-Object LastWriteTime -Descending | Select-Object -First 80
if (-not $files) { Write-Host 'Nothing found.' -ForegroundColor Green; return }
foreach ($f in $files) {
    $sig = ''
    if ($f.Extension -match '^\.(exe|dll)$') { $sig = (Get-AuthenticodeSignature -LiteralPath $f.FullName).Status }
    $color = if ($sig -and $sig -ne 'Valid') { 'Yellow' } else { 'Gray' }
    Write-Host ("{0}  {1,-10} {2}" -f $f.LastWriteTime, $sig, $f.FullName) -ForegroundColor $color
}
'@

$ScriptProcSigs = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: running processes without a valid signature ===" -ForegroundColor Magenta
$seen = @{}
$count = 0
foreach ($p in (Get-Process | Where-Object { $_.Path } | Sort-Object Path)) {
    if ($seen.ContainsKey($p.Path)) { continue }
    $seen[$p.Path] = $true
    $sig = Get-AuthenticodeSignature -LiteralPath $p.Path
    if ($sig.Status -ne 'Valid') {
        $count++
        Write-Host ("[{0}] {1}" -f $sig.Status, $p.ProcessName) -ForegroundColor Yellow
        Write-Host ("      {0}" -f $p.Path) -ForegroundColor DarkGray
    }
}
if (-not $count) { Write-Host 'Every running process with a readable path is validly signed.' -ForegroundColor Green }
else { Write-Host ("`n{0} unsigned process(es). Plenty of legit hobby software is unsigned, so review each one." -f $count) -ForegroundColor Cyan }
'@

$ScriptUsb = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: USB history ===" -ForegroundColor Magenta
Write-Host 'Connected right now:' -ForegroundColor Cyan
$now = Get-CimInstance Win32_DiskDrive | Where-Object { $_.InterfaceType -eq 'USB' }
if ($now) { $now | ForEach-Object { Write-Host ("  {0}  ({1:N1} GB)" -f $_.Model, ($_.Size / 1GB)) } } else { Write-Host '  None.' }
Write-Host "`nEvery USB storage device this PC has seen:" -ForegroundColor Cyan
$rows = foreach ($dev in Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR') {
    foreach ($inst in Get-ChildItem $dev.PSPath) {
        $p = Get-ItemProperty $inst.PSPath
        [pscustomobject]@{ Name = $p.FriendlyName; Class = $dev.PSChildName; Serial = $inst.PSChildName }
    }
}
if ($rows) { $rows | Format-Table -AutoSize -Wrap } else { Write-Host '  No history found.' -ForegroundColor Yellow }
'@

$ScriptSysInfo = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: system info ===" -ForegroundColor Magenta
$os  = Get-CimInstance Win32_OperatingSystem
$cs  = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
Write-Host ("User         : {0}\{1}" -f $env:COMPUTERNAME, $env:USERNAME)
Write-Host ("Windows      : {0} (build {1})" -f $os.Caption, $os.BuildNumber)
Write-Host ("Installed    : {0}" -f $os.InstallDate)
Write-Host ("Last boot    : {0}" -f $os.LastBootUpTime)
Write-Host ("Time zone    : {0}" -f (Get-TimeZone).Id)
Write-Host ("Machine      : {0} {1}" -f $cs.Manufacturer, $cs.Model)
Write-Host ("CPU          : {0}" -f $cpu.Name)
Write-Host ("RAM          : {0:N1} GB" -f ($cs.TotalPhysicalMemory / 1GB))
Get-CimInstance Win32_VideoController | ForEach-Object { Write-Host ("GPU          : {0}" -f $_.Name) }
$sb = Confirm-SecureBootUEFI
Write-Host ("Secure Boot  : {0}" -f $(if ($null -eq $sb) { 'unknown (needs Administrator / UEFI)' } else { $sb }))
Write-Host "`nDrives:" -ForegroundColor Cyan
Get-CimInstance Win32_LogicalDisk | ForEach-Object {
    Write-Host ("  {0} {1,-12} {2:N0} GB total, {3:N0} GB free" -f $_.DeviceID, $_.VolumeName, ($_.Size / 1GB), ($_.FreeSpace / 1GB))
}
'@

$ScriptDefender = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Defender + exclusions ===" -ForegroundColor Magenta
$st = Get-MpComputerStatus
if ($st) {
    Write-Host ("Antivirus enabled   : {0}" -f $st.AntivirusEnabled)
    Write-Host ("Real-time protection: {0}" -f $st.RealTimeProtectionEnabled)
    Write-Host ("Tamper protection   : {0}" -f $st.IsTamperProtected)
    Write-Host ("Signatures updated  : {0}" -f $st.AntivirusSignatureLastUpdated)
    Write-Host ("Last quick scan     : {0}" -f $st.QuickScanEndTime)
    Write-Host ("Last full scan      : {0}" -f $st.FullScanEndTime)
} else { Write-Host 'Defender status unavailable (a third-party antivirus may be in control).' -ForegroundColor Yellow }

$pol = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender').DisableAntiSpyware
if ($pol -eq 1) { Write-Host 'Policy DisableAntiSpyware = 1 (Defender turned off by policy)' -ForegroundColor Red }

Write-Host "`nThird-party antivirus registered:" -ForegroundColor Cyan
Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct | ForEach-Object { Write-Host ("  {0}" -f $_.displayName) }

Write-Host "`nExclusions (cheat files are often hidden here):" -ForegroundColor Cyan
$pref = Get-MpPreference
$any = $false
foreach ($pair in @(@('Paths', $pref.ExclusionPath), @('Processes', $pref.ExclusionProcess), @('Extensions', $pref.ExclusionExtension))) {
    foreach ($v in $pair[1]) {
        if (-not $v) { continue }
        $any = $true
        if ($v -match 'administrator') { Write-Host '  Run as Administrator to read exclusions.' -ForegroundColor Red; return }
        Write-Host ("  [{0}] {1}" -f $pair[0], $v) -ForegroundColor Yellow
    }
}
if (-not $any) { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nRecent threat detections:" -ForegroundColor Cyan
$det = Get-MpThreatDetection | Sort-Object InitialDetectionTime -Descending | Select-Object -First 15
if ($det) { $det | ForEach-Object { Write-Host ("  {0}  {1}" -f $_.InitialDetectionTime, ($_.Resources -join ', ')) -ForegroundColor Yellow } }
else { Write-Host '  None recorded.' -ForegroundColor Green }
'@

$ScriptVm = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: virtual machine check ===" -ForegroundColor Magenta
$rx = '(?i)virtual|vmware|vbox|qemu|kvm|xen|hyper-v|parallels|bochs'
$cs   = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
$flags = 0
Write-Host ("Manufacturer : {0}" -f $cs.Manufacturer)
Write-Host ("Model        : {0}" -f $cs.Model)
Write-Host ("BIOS         : {0} {1}" -f $bios.Manufacturer, $bios.SMBIOSBIOSVersion)
if ("$($cs.Manufacturer) $($cs.Model) $($bios.Manufacturer) $($bios.SerialNumber)" -match $rx) { $flags++; Write-Host '  -> Hardware strings look virtual.' -ForegroundColor Yellow }

$procs = Get-Process | Where-Object { $_.ProcessName -match 'vmtoolsd|vmwaretray|vboxservice|vboxtray|qemu-ga|prl_' }
foreach ($p in $procs) { $flags++; Write-Host ("  -> VM guest process running: {0}" -f $p.ProcessName) -ForegroundColor Yellow }

$macs = '^(00-05-69|00-0C-29|00-1C-14|00-50-56|08-00-27|00-15-5D)'
Get-NetAdapter | Where-Object { $_.MacAddress -match $macs } | ForEach-Object {
    $flags++
    Write-Host ("  -> Adapter with a VM MAC prefix: {0} ({1})" -f $_.Name, $_.MacAddress) -ForegroundColor Yellow
}
Write-Host ("Hypervisor present: {0}" -f $cs.HypervisorPresent)
if (-not $flags) { Write-Host "`nNo VM signs found." -ForegroundColor Green }
Write-Host "`nNote: 'Hypervisor present = True' alone is common on real PCs (WSL, Core Isolation)." -ForegroundColor DarkGray
'@

$ScriptConnections = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: network connections + remote tools ===" -ForegroundColor Magenta
$remote = '(?i)anydesk|teamviewer|rustdesk|parsec|ultraviewer|splashtop|ammyy|vnc|remotely|screenconnect|chromoting|quickassist|mstsc|supremo'
Write-Host 'Remote-access software running:' -ForegroundColor Cyan
$r = Get-Process | Where-Object { $_.ProcessName -match $remote }
if ($r) { $r | ForEach-Object { Write-Host ("  {0} (PID {1})" -f $_.ProcessName, $_.Id) -ForegroundColor Yellow } }
else { Write-Host '  None.' -ForegroundColor Green }

$names = @{}
Get-Process | ForEach-Object { $names[[int]$_.Id] = $_.ProcessName }
$rows = Get-NetTCPConnection -State Established | Where-Object { $_.RemoteAddress -notmatch '^(127\.|::1)' } | ForEach-Object {
    [pscustomobject]@{ Process = $names[[int]$_.OwningProcess]; Remote = ("{0}:{1}" -f $_.RemoteAddress, $_.RemotePort) }
}
Write-Host "`nRoblox connections:" -ForegroundColor Cyan
$rb = $rows | Where-Object { $_.Process -match 'Roblox' }
if ($rb) { $rb | Format-Table -AutoSize } else { Write-Host '  Roblox has no open connections right now.' }

Write-Host 'Established connections grouped by process:' -ForegroundColor Cyan
$rows | Group-Object Process | Sort-Object Count -Descending | Select-Object Count, Name,
    @{ n = 'Examples'; e = { ($_.Group | Select-Object -First 3 -ExpandProperty Remote) -join ', ' } } | Format-Table -AutoSize -Wrap
'@

$ScriptDns = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: DNS cache + hosts file ===" -ForegroundColor Magenta
$cache = @(Get-DnsClientCache | Select-Object -ExpandProperty Entry -Unique)
Write-Host ("{0} entries in the DNS cache." -f $cache.Count)
if ($cache.Count -lt 15) { Write-Host 'Very small cache - it may have been flushed with ipconfig /flushdns or a recent reboot.' -ForegroundColor Yellow }
$rx = '(?i)scriptblox|rscripts|wearedevs|v3rmillion|rbxscript|robloxscripts|krnl|fluxus|solara|jjsploit|synapse|sirhurt|script-ware|celery|arceus|evon\.|vegax'
Write-Host "`nScript hub / executor domains in the cache:" -ForegroundColor Cyan
$hit = $cache | Where-Object { $_ -match $rx }
if ($hit) { $hit | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow } } else { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nHosts file (active lines only):" -ForegroundColor Cyan
$lines = Get-Content "$env:windir\System32\drivers\etc\hosts" | Where-Object { $_.Trim() -and -not $_.Trim().StartsWith('#') }
if ($lines) { $lines | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow } } else { Write-Host '  Default (nothing added).' -ForegroundColor Green }
'@

$ScriptNetHistory = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: network history + hotspot signs ===" -ForegroundColor Magenta
function Convert-NetDate($b) {
    try {
        return [datetime]::new([BitConverter]::ToUInt16($b, 0), [BitConverter]::ToUInt16($b, 2), [BitConverter]::ToUInt16($b, 6), [BitConverter]::ToUInt16($b, 8), [BitConverter]::ToUInt16($b, 10), [BitConverter]::ToUInt16($b, 12))
    } catch { return $null }
}
$types = @{ 6 = 'Wired'; 23 = 'VPN'; 71 = 'Wireless'; 243 = 'Mobile broadband' }
$base = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles'
$rows = foreach ($k in Get-ChildItem $base) {
    $p = Get-ItemProperty $k.PSPath
    [pscustomobject]@{
        Name      = $p.ProfileName
        Type      = $types[[int]$p.NameType]
        Created   = Convert-NetDate $p.DateCreated
        LastSeen  = Convert-NetDate $p.DateLastConnected
    }
}
if ($rows) { $rows | Sort-Object LastSeen -Descending | Format-Table -AutoSize } else { Write-Host 'No profiles found.' -ForegroundColor Yellow }

Write-Host 'Profiles that look like a phone hotspot:' -ForegroundColor Cyan
$ph = $rows | Where-Object { $_.Name -match '(?i)iphone|android|galaxy|pixel|oneplus|xiaomi|redmi|huawei|hotspot|moto' }
if ($ph) { $ph | ForEach-Object { Write-Host ("  {0}  (last {1})" -f $_.Name, $_.LastSeen) -ForegroundColor Yellow } } else { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nMobile Hotspot service (icssvc): $((Get-Service icssvc).Status)" -ForegroundColor Cyan
Write-Host 'Virtual / tethering adapters:' -ForegroundColor Cyan
$ad = Get-NetAdapter -IncludeHidden | Where-Object { $_.InterfaceDescription -match '(?i)wi-?fi direct|hosted network|remote ndis|tether' }
if ($ad) { $ad | ForEach-Object { Write-Host ("  {0} - {1} [{2}]" -f $_.Name, $_.InterfaceDescription, $_.Status) } } else { Write-Host '  None.' }
'@

$ScriptStartup = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: startup items ===" -ForegroundColor Magenta
function Get-ExePath([string]$cmd) {
    if ($cmd -match '^\s*"([^"]+)"') { return $Matches[1] }
    if ($cmd -match '^\s*([A-Za-z]:\\.*?\.(exe|bat|cmd|ps1|vbs|lnk|dll))') { return $Matches[1] }
    return $cmd.Trim()
}
$keys = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce'
)
foreach ($k in $keys) {
    $props = Get-ItemProperty $k
    if (-not $props) { continue }
    Write-Host "`n$k" -ForegroundColor Cyan
    foreach ($n in ($props.PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' })) {
        $path = Get-ExePath ([string]$n.Value)
        $sig = if (Test-Path -LiteralPath $path -PathType Leaf) { (Get-AuthenticodeSignature -LiteralPath $path).Status } else { 'FileMissing' }
        $color = if ($sig -eq 'Valid') { 'Gray' } else { 'Yellow' }
        Write-Host ("  [{0}] {1} -> {2}" -f $sig, $n.Name, $path) -ForegroundColor $color
    }
}
Write-Host "`nStartup folders:" -ForegroundColor Cyan
foreach ($d in "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup", "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp") {
    Write-Host "  $d"
    Get-ChildItem $d -Force -File | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object { Write-Host ("    {0}  ({1})" -f $_.Name, $_.LastWriteTime) -ForegroundColor Yellow }
}
'@

$ScriptTasks = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: non-Microsoft scheduled tasks ===" -ForegroundColor Magenta
$tasks = Get-ScheduledTask | Where-Object { $_.TaskPath -notlike '\Microsoft\*' }
if (-not $tasks) { Write-Host 'None.' -ForegroundColor Green; return }
foreach ($t in $tasks) {
    $info = Get-ScheduledTaskInfo -TaskName $t.TaskName -TaskPath $t.TaskPath
    foreach ($a in $t.Actions) {
        $exe = [Environment]::ExpandEnvironmentVariables([string]$a.Execute).Trim('"')
        $sig = if ($exe -and (Test-Path -LiteralPath $exe -PathType Leaf)) { (Get-AuthenticodeSignature -LiteralPath $exe).Status } else { 'n/a' }
        $color = if ($sig -eq 'Valid') { 'Gray' } else { 'Yellow' }
        Write-Host ("[{0}] {1}  ({2}, last run {3})" -f $sig, $t.TaskName, $t.State, $info.LastRunTime) -ForegroundColor $color
        Write-Host ("      {0} {1}" -f $exe, $a.Arguments) -ForegroundColor DarkGray
    }
}
'@

$ScriptServices = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: services outside Windows + unsigned drivers ===" -ForegroundColor Magenta
Write-Host 'Services running from outside the Windows folder:' -ForegroundColor Cyan
$n = 0
foreach ($s in (Get-CimInstance Win32_Service | Where-Object { $_.PathName -and $_.PathName -notmatch '(?i)\\Windows\\' })) {
    $path = if ($s.PathName -match '^\s*"([^"]+)"') { $Matches[1] } else { ($s.PathName -split ' -| /')[0].Trim() }
    $sig = if (Test-Path -LiteralPath $path -PathType Leaf) { (Get-AuthenticodeSignature -LiteralPath $path).Status } else { 'n/a' }
    if ($sig -ne 'Valid') {
        $n++
        Write-Host ("[{0}] {1} ({2}, {3})" -f $sig, $s.Name, $s.State, $s.StartMode) -ForegroundColor Yellow
        Write-Host ("      {0}" -f $path) -ForegroundColor DarkGray
    }
}
if (-not $n) { Write-Host '  All of them are validly signed.' -ForegroundColor Green }

Write-Host "`nUnsigned drivers:" -ForegroundColor Cyan
$d = Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.IsSigned -eq $false -and $_.DeviceName }
if ($d) { $d | ForEach-Object { Write-Host ("  {0}  ({1})" -f $_.DeviceName, $_.Manufacturer) -ForegroundColor Yellow } } else { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nDriver files changed in the last 30 days:" -ForegroundColor Cyan
$new = Get-ChildItem "$env:windir\System32\drivers" -Filter *.sys -File | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-30) } | Sort-Object LastWriteTime -Descending
if ($new) { $new | ForEach-Object { Write-Host ("  {0}  {1}" -f $_.LastWriteTime, $_.Name) } } else { Write-Host '  None.' }
'@

$ScriptMacro = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: macro / auto-clicker scan ===" -ForegroundColor Magenta
$strong = '(?i)autohotkey|\bahk\b|auto-?clicker|autoclick|tinytask|jitbit|macro ?recorder|x-?mouse ?button|clickermann|mouse ?recorder|pulover|blitz ?click'
$periph = '(?i)razer synapse|logitech|lghub|bloody|a4tech|steelseries|corsair|\bicue\b'

Write-Host "`nRunning processes:" -ForegroundColor Cyan
$hit = $false
foreach ($p in Get-Process) {
    $label = '{0} {1}' -f $p.ProcessName, $p.Path
    if ($label -match $strong)      { $hit = $true; Write-Host ("  [macro/clicker] {0} (PID {1})  {2}" -f $p.ProcessName, $p.Id, $p.Path) -ForegroundColor Yellow }
    elseif ($label -match $periph)  { $hit = $true; Write-Host ("  [peripheral software] {0}" -f $p.ProcessName) -ForegroundColor DarkYellow }
}
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nInstalled programs:" -ForegroundColor Cyan
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
$hit = $false
foreach ($a in (Get-ItemProperty $keys | Where-Object { $_.DisplayName })) {
    if ($a.DisplayName -match $strong)     { $hit = $true; Write-Host ("  [macro/clicker] {0}" -f $a.DisplayName) -ForegroundColor Yellow }
    elseif ($a.DisplayName -match $periph) { $hit = $true; Write-Host ("  [peripheral software] {0}" -f $a.DisplayName) -ForegroundColor DarkYellow }
}
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nAutoHotkey scripts and clicker files (depth 4):" -ForegroundColor Cyan
$roots = "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents", $env:APPDATA
$files = Get-ChildItem -Path $roots -Recurse -Depth 4 -Force -File | Where-Object { $_.Extension -match '^\.(ahk|ahk2)$' -or $_.Name -match $strong }
if ($files) { $files | ForEach-Object { Write-Host ("  {0}  ({1})" -f $_.FullName, $_.LastWriteTime) -ForegroundColor Yellow } } else { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nNote: mouse/keyboard software can hold legit macro profiles. Ask to see the profile before judging." -ForegroundColor DarkGray
'@


$ScriptFlags = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: FastFlags + bootstrapper mods ===" -ForegroundColor Magenta
$found = $false
foreach ($v in Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Directory) {
    $ff = Join-Path $v.FullName 'ClientSettings\ClientAppSettings.json'
    if (Test-Path -LiteralPath $ff) {
        $found = $true
        Write-Host ("`n{0}  (modified {1})" -f $ff, (Get-Item -LiteralPath $ff).LastWriteTime) -ForegroundColor Yellow
        try { (Get-Content -LiteralPath $ff -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { Write-Host ("  {0} = {1}" -f $_.Name, $_.Value) } }
        catch { Get-Content -LiteralPath $ff }
    }
}
foreach ($b in 'Bloxstrap', 'Fishstrap', 'Voidstrap') {
    $root = "$env:LOCALAPPDATA\$b"
    if (-not (Test-Path $root)) { continue }
    $found = $true
    Write-Host ("`n{0} is installed ({1})" -f $b, $root) -ForegroundColor Cyan
    $mods = Get-ChildItem "$root\Modifications" -Recurse -File -Force
    if ($mods) {
        Write-Host '  Files in Modifications (replaced game assets):' -ForegroundColor Yellow
        $mods | Select-Object -First 60 | ForEach-Object { Write-Host ("    {0}  ({1})" -f $_.FullName.Replace($root, '.'), $_.LastWriteTime) }
    } else { Write-Host '  No modification files.' -ForegroundColor Green }
    foreach ($j in Get-ChildItem "$root\Modifications" -Recurse -Filter ClientAppSettings.json -Force) {
        Write-Host ("  FastFlags in {0}:" -f $j.FullName) -ForegroundColor Yellow
        try { (Get-Content -LiteralPath $j.FullName -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { Write-Host ("    {0} = {1}" -f $_.Name, $_.Value) } } catch {}
    }
}
if (-not $found) { Write-Host 'No FastFlag files or bootstrapper folders found.' -ForegroundColor Green }
Write-Host "`nNote: FastFlags and bootstrappers are allowed in some cases. Ask what each flag does." -ForegroundColor DarkGray
'@

$ScriptReinstall = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Roblox reinstall + cache timeline ===" -ForegroundColor Magenta
$vers = "$env:LOCALAPPDATA\Roblox\Versions"
Write-Host 'Version folders:' -ForegroundColor Cyan
foreach ($v in (Get-ChildItem $vers -Directory | Sort-Object CreationTime)) {
    $exe = Join-Path $v.FullName 'RobloxPlayerBeta.exe'
    $e = Get-Item -LiteralPath $exe
    Write-Host ("  {0}  created {1}  player exe {2}" -f $v.Name, $v.CreationTime, $(if ($e) { $e.LastWriteTime } else { 'missing' }))
}
$logs = @(Get-ChildItem "$env:LOCALAPPDATA\Roblox\logs" -File | Sort-Object CreationTime)
Write-Host "`nLogs:" -ForegroundColor Cyan
if ($logs) {
    Write-Host ("  {0} files, oldest created {1}, newest {2}" -f $logs.Count, $logs[0].CreationTime, $logs[-1].CreationTime)
    if ($logs[0].CreationTime -gt (Get-Date).AddDays(-2)) {
        Write-Host '  No logs older than 2 days: logs may have been wiped, or Roblox was just reinstalled.' -ForegroundColor Yellow
    }
} else { Write-Host '  No logs at all.' -ForegroundColor Yellow }
Write-Host "`nCache and storage folders:" -ForegroundColor Cyan
foreach ($p in "$env:TEMP\Roblox", "$env:LOCALAPPDATA\Roblox\LocalStorage", "$env:LOCALAPPDATA\Roblox\Downloads", "$env:LOCALAPPDATA\Roblox") {
    $i = Get-Item $p -Force
    if ($i) { Write-Host ("  {0}  created {1}, modified {2}" -f $p, $i.CreationTime, $i.LastWriteTime) } else { Write-Host ("  {0}  (not found)" -f $p) -ForegroundColor DarkGray }
}
Write-Host "`nNote: Roblox updates itself and adds new Version folders often, so a recent folder alone means little." -ForegroundColor DarkGray
'@

$ScriptScriptScan = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Roblox exploit script content scan ===" -ForegroundColor Magenta
Write-Host 'Reading .lua / .luau / .txt files (depth 5). This can take a few minutes...' -ForegroundColor DarkGray
$rx = 'loadstring|HttpGet|getgenv|getrenv|hookfunction|hookmetamethod|syn\.request|Drawing\.new|firesignal|fireclickdetector|setclipboard|identifyexecutor|queue_on_teleport|isexecutorclosure|checkcaller|getrawmetatable|setreadonly'
$roots = "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents", $env:APPDATA, $env:LOCALAPPDATA
$n = 0
Get-ChildItem -Path $roots -Recurse -Depth 5 -Force -File -Include *.lua, *.luau, *.txt | Where-Object {
    $_.Length -gt 0 -and $_.Length -lt 2MB -and $_.FullName -notmatch '\\(Roblox\\logs|Packages|node_modules|HennyWare)\\'
} | ForEach-Object {
    $m = Select-String -LiteralPath $_.FullName -Pattern $rx -List
    if ($m) {
        $n++
        $line = $m.Line.Trim()
        if ($line.Length -gt 120) { $line = $line.Substring(0, 120) }
        Write-Host ("{0}  ({1})" -f $_.FullName, $_.LastWriteTime) -ForegroundColor Yellow
        Write-Host ("      line {0}: {1}" -f $m.LineNumber, $line) -ForegroundColor DarkGray
    }
}
if (-not $n) { Write-Host 'No exploit-style scripts found.' -ForegroundColor Green } else { Write-Host ("`n{0} file(s) matched." -f $n) -ForegroundColor Cyan }
'@

$ScriptBrowser = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: browser history keyword scan ===" -ForegroundColor Magenta
Write-Host 'Only URLs matching cheat/executor keywords are shown. Nothing else is printed or saved.' -ForegroundColor DarkGray
$rx = '(?i)scriptblox|rscripts|wearedevs|v3rmillion|rbxscript|robloxscripts|getsolara|solara\.|krnl|fluxus|jjsploit|synapse|sirhurt|script-ware|celery|arceus|vegax|delta-?executor|hydrogen|wave-?executor|executor|exploit|aimbot|roblox-?(hack|cheat|script)|pastebin\.com/raw|rentry\.co|loadstring'
$dbs = @(
    "$env:LOCALAPPDATA\Google\Chrome\User Data\*\History",
    "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\History",
    "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\*\History",
    "$env:APPDATA\Opera Software\Opera Stable\History",
    "$env:APPDATA\Opera Software\Opera GX Stable\History",
    "$env:APPDATA\Mozilla\Firefox\Profiles\*\places.sqlite"
)
$total = 0
foreach ($pattern in $dbs) {
    foreach ($f in Get-ChildItem $pattern -File -Force) {
        $bytes = $null
        try {
            $fs = [IO.File]::Open($f.FullName, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]'ReadWrite,Delete')
            $ms = New-Object IO.MemoryStream
            $fs.CopyTo($ms); $fs.Close()
            $bytes = $ms.ToArray()
        } catch { Write-Host ("  Could not read {0}" -f $f.FullName) -ForegroundColor DarkGray; continue }
        $text = [Text.Encoding]::GetEncoding(28591).GetString($bytes)
        $urls = [regex]::Matches($text, 'https?://[\x21-\x7e]{4,200}') | ForEach-Object { $_.Value } | Where-Object { $_ -match $rx } | Sort-Object -Unique | Select-Object -First 25
        $label = $f.FullName.Replace($env:LOCALAPPDATA, '%LOCALAPPDATA%').Replace($env:APPDATA, '%APPDATA%')
        if ($urls) {
            $total += @($urls).Count
            Write-Host ("`n{0}" -f $label) -ForegroundColor Cyan
            $urls | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
        } else { Write-Host ("  {0}: nothing matched" -f $label) -ForegroundColor DarkGray }
    }
}
if (-not $total) { Write-Host "`nNo keyword hits." -ForegroundColor Green }
Write-Host "`nNote: this reads raw database bytes, so it can also catch entries that were deleted from history." -ForegroundColor DarkGray
'@

$ScriptAmcache = @'
$ErrorActionPreference = 'Continue'
Write-Host "`n=== HennyWare: Amcache - programs seen, including deleted ones ===" -ForegroundColor Magenta
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { Write-Host 'Needs Administrator.' -ForegroundColor Red; return }
$src = "$env:windir\appcompat\Programs\Amcache.hve"
$tmp = Join-Path $env:TEMP 'hw_amcache.hve'
Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
& esentutl.exe /y /vss $src /d $tmp 2>&1 | Out-Null
if (-not (Test-Path -LiteralPath $tmp)) { Write-Host 'Could not make a snapshot copy of Amcache.hve.' -ForegroundColor Red; return }
& reg.exe load HKLM\HW_AMCACHE $tmp 2>&1 | Out-Null
$rows = @()
try {
    $k = 'HKLM:\HW_AMCACHE\Root\InventoryApplicationFile'
    $rows = @(Get-ChildItem $k -ErrorAction Stop | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath
        [pscustomobject]@{ Path = $p.LowerCaseLongPath; Name = $p.Name; Publisher = $p.Publisher; Size = $p.Size }
    })
} catch { Write-Host 'Could not read the Amcache inventory.' -ForegroundColor Red }
Write-Host ("{0} entries in Amcache." -f $rows.Count)
$missing = $rows | Where-Object { $_.Path -and -not (Test-Path -LiteralPath $_.Path) -and $_.Path -notmatch '(?i)\\windows\\' }
Write-Host "`nSeen by Windows but no longer on disk (deleted or moved):" -ForegroundColor Cyan
if ($missing) { $missing | Select-Object -First 120 | ForEach-Object { Write-Host ("  {0}" -f $_.Path) -ForegroundColor Yellow } } else { Write-Host '  None.' -ForegroundColor Green }
Write-Host "`nProgram files in user folders:" -ForegroundColor Cyan
$rows | Where-Object { $_.Path -match '(?i)\\users\\' -and $_.Path -notmatch '(?i)\\appdata\\local\\(microsoft|programs|google|temp\\.*(setup|install))' } | Select-Object -First 120 | ForEach-Object {
    Write-Host ("  {0}  [{1}]" -f $_.Path, $_.Publisher)
}
$rows = $null; $k = $null
[gc]::Collect(); [gc]::WaitForPendingFinalizers(); Start-Sleep -Milliseconds 800
& reg.exe unload HKLM\HW_AMCACHE 2>&1 | Out-Null
Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
'@

$ScriptShim = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: ShimCache (AppCompatCache) ===" -ForegroundColor Magenta
$b = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\AppCompatCache').AppCompatCache
if (-not $b) { Write-Host 'Could not read AppCompatCache (needs Administrator).' -ForegroundColor Red; return }
$off = [int][BitConverter]::ToUInt32($b, 0)
$rows = New-Object System.Collections.ArrayList
while ($off -lt ($b.Length - 14)) {
    if ([Text.Encoding]::ASCII.GetString($b, $off, 4) -ne '10ts') { break }
    $size = [int][BitConverter]::ToUInt32($b, $off + 8)
    $plen = [int][BitConverter]::ToUInt16($b, $off + 12)
    $path = [Text.Encoding]::Unicode.GetString($b, $off + 14, $plen)
    $ft   = [BitConverter]::ToInt64($b, $off + 14 + $plen)
    $mod  = $null
    try { if ($ft -gt 0) { $mod = [DateTime]::FromFileTime($ft) } } catch {}
    [void]$rows.Add([pscustomobject]@{ Modified = $mod; Path = $path })
    $off += 12 + $size
}
Write-Host ("{0} entries (newest first). 'Modified' is the file's own timestamp, not when it ran." -f $rows.Count)
$n = 0
foreach ($r in $rows) {
    if ($r.Path -notmatch '(?i)\.(exe|bat|cmd|com)$') { continue }
    $gone = -not (Test-Path -LiteralPath $r.Path)
    $color = if ($gone) { 'Yellow' } else { 'Gray' }
    Write-Host ("{0}  {1}{2}" -f $r.Modified, $r.Path, $(if ($gone) { '   [file no longer exists]' } else { '' })) -ForegroundColor $color
    $n++
    if ($n -ge 150) { break }
}
'@

$ScriptPca = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: PCA launch log (Windows 11 22H2+) ===" -ForegroundColor Magenta
$f = "$env:windir\appcompat\pca\PcaAppLaunchDic.txt"
if (-not (Test-Path -LiteralPath $f)) { Write-Host 'File not found: older Windows build, deleted log, or not running as Administrator.' -ForegroundColor Yellow; return }
Write-Host ("Log last modified {0}" -f (Get-Item -LiteralPath $f).LastWriteTime)
Get-Content -LiteralPath $f | ForEach-Object {
    $p = $_ -split '\|'
    if ($p.Count -ge 2) { [pscustomobject]@{ Time = $p[1]; Program = $p[0] } }
} | Sort-Object Time -Descending | Select-Object -First 120 | Format-Table -AutoSize -Wrap
'@

$ScriptPsHistory = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: PowerShell history ===" -ForegroundColor Magenta
$h = "$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt"
if (-not (Test-Path -LiteralPath $h)) { Write-Host 'No history file: never used, history turned off, or the file was deleted.' -ForegroundColor Yellow; return }
$item = Get-Item -LiteralPath $h
Write-Host ("History file: {0} lines, last modified {1}" -f (Get-Content -LiteralPath $h).Count, $item.LastWriteTime)
$rx = '(?i)Add-MpPreference|Set-MpPreference|ExclusionPath|DisableRealtime|Clear-EventLog|wevtutil\s+cl|Remove-Item.*(Prefetch|Recent)|fsutil\s+usn\s+deletejournal|vssadmin\s+delete|bcdedit|Invoke-Expression|\biex\b|DownloadString|DownloadFile|-enc\b|FromBase64String|reg\s+(add|delete)|sdelete|cipher\s+/w|Stop-Service|sc\s+(stop|config)|netsh\s+advfirewall|Disable-'
$lines = Get-Content -LiteralPath $h
Write-Host "`nLines that look like cover-up or tampering commands:" -ForegroundColor Cyan
$n = 0
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match $rx) {
        $n++
        $t = $lines[$i]; if ($t.Length -gt 200) { $t = $t.Substring(0, 200) }
        Write-Host ("  #{0}: {1}" -f ($i + 1), $t) -ForegroundColor Yellow
    }
}
if (-not $n) { Write-Host '  None.' -ForegroundColor Green }
Write-Host "`nLast 30 commands:" -ForegroundColor Cyan
$lines | Select-Object -Last 30 | ForEach-Object { $t = $_; if ($t.Length -gt 200) { $t = $t.Substring(0, 200) }; Write-Host "  $t" }
'@

$ScriptForensicSettings = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: forensic settings + logging switches ===" -ForegroundColor Magenta
function Show-Setting($label, $value, $badWhen) {
    $isBad = $false
    if ($null -eq $value) { $txt = 'not set / unreadable' } else { $txt = "$value"; if ($badWhen -and ($value -eq $badWhen.Bad)) { $isBad = $true } }
    $color = if ($isBad) { 'Red' } else { 'Gray' }
    Write-Host ("  {0,-42} {1}{2}" -f $label, $txt, $(if ($isBad) { '   <-- FLAG' } else { '' })) -ForegroundColor $color
}
Write-Host 'Registry switches:' -ForegroundColor Cyan
$adv = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Show-Setting 'Track programs (Start_TrackProgs)' $adv.Start_TrackProgs @{ Bad = 0 }
Show-Setting 'Track documents (Start_TrackDocs)' $adv.Start_TrackDocs @{ Bad = 0 }
Show-Setting 'EnablePrefetcher' (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters').EnablePrefetcher @{ Bad = 0 }
Show-Setting 'NoRecentDocsHistory policy' (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer').NoRecentDocsHistory @{ Bad = 1 }
Show-Setting 'BAM driver start type' (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\bam').Start @{ Bad = 4 }
Write-Host "`nNTFS last-access updates:" -ForegroundColor Cyan
fsutil behavior query disablelastaccess
Write-Host "`nServices that forensics depend on:" -ForegroundColor Cyan
foreach ($n in 'EventLog', 'SysMain', 'PcaSvc', 'DPS', 'Schedule', 'Winmgmt', 'WSearch', 'VSS', 'WinDefend') {
    $s = Get-Service $n
    if (-not $s) { Write-Host ("  {0,-12} not found" -f $n) -ForegroundColor Yellow; continue }
    $start = (Get-CimInstance Win32_Service -Filter "Name='$n'").StartMode
    $bad = ($start -eq 'Disabled') -or ($s.Status -ne 'Running' -and $n -in 'EventLog', 'DPS', 'PcaSvc', 'SysMain', 'Winmgmt')
    Write-Host ("  {0,-12} {1,-10} start: {2}{3}" -f $n, $s.Status, $start, $(if ($bad) { '   <-- FLAG' } else { '' })) -ForegroundColor $(if ($bad) { 'Red' } else { 'Gray' })
}
Write-Host "`nEvent log sizes (tiny logs lose history fast):" -ForegroundColor Cyan
Get-WinEvent -ListLog System, Application, Security, 'Microsoft-Windows-PowerShell/Operational' | ForEach-Object {
    $flag = ($_.MaximumSizeInBytes -lt 1MB) -or (-not $_.IsEnabled)
    Write-Host ("  {0,-45} max {1,6:N0} KB  records {2,7}  enabled {3}{4}" -f $_.LogName, ($_.MaximumSizeInBytes / 1KB), $_.RecordCount, $_.IsEnabled, $(if ($flag) { '   <-- FLAG' } else { '' })) -ForegroundColor $(if ($flag) { 'Red' } else { 'Gray' })
}
Write-Host "`nUSN journal:" -ForegroundColor Cyan
$u = fsutil usn queryjournal $env:SystemDrive 2>&1
if ($u -match 'Usn Journal ID') { Write-Host '  Active.' -ForegroundColor Green; $u | Select-Object -First 4 | ForEach-Object { Write-Host "  $_" } }
else { Write-Host '  Not active or not readable (run as Administrator).' -ForegroundColor Red }
'@

$ScriptOrigins = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: where files were downloaded from ===" -ForegroundColor Magenta
$dirs = "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents"
$files = Get-ChildItem -Path $dirs -Recurse -Depth 2 -Force -File | Where-Object { $_.Extension -match '^\.(exe|dll|zip|rar|7z|msi|bat|cmd|ps1|lua|luau|jar|rbxm)$' } | Sort-Object LastWriteTime -Descending | Select-Object -First 150
$n = 0
foreach ($f in $files) {
    $z = Get-Content -LiteralPath $f.FullName -Stream Zone.Identifier
    if (-not $z) { continue }
    $hostUrl = ($z | Where-Object { $_ -like 'HostUrl=*' }) -replace '^HostUrl=', ''
    $refUrl  = ($z | Where-Object { $_ -like 'ReferrerUrl=*' }) -replace '^ReferrerUrl=', ''
    $n++
    Write-Host ("{0}  {1}" -f $f.LastWriteTime, $f.FullName) -ForegroundColor Cyan
    if ($hostUrl) { Write-Host ("      from     : {0}" -f $hostUrl) -ForegroundColor Yellow }
    if ($refUrl)  { Write-Host ("      referrer : {0}" -f $refUrl) -ForegroundColor DarkGray }
}
if (-not $n) { Write-Host 'No download-origin data found (files copied from USB or origin data stripped).' -ForegroundColor Yellow }
'@

$ScriptTempExes = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: unsigned programs in Temp / ProgramData / AppData (30 days) ===" -ForegroundColor Magenta
$cut = (Get-Date).AddDays(-30)
$roots = $env:TEMP, "$env:windir\Temp", $env:ProgramData, $env:PUBLIC, $env:APPDATA, $env:LOCALAPPDATA
$files = Get-ChildItem -Path $roots -Recurse -Depth 3 -Force -File | Where-Object {
    $_.LastWriteTime -gt $cut -and $_.Extension -match '^\.(exe|dll|sys)$' -and $_.FullName -notmatch '\\(Microsoft|Packages|WindowsApps|HennyWare)\\'
} | Sort-Object LastWriteTime -Descending | Select-Object -First 300
$n = 0
foreach ($f in $files) {
    $sig = Get-AuthenticodeSignature -LiteralPath $f.FullName
    if ($sig.Status -ne 'Valid') {
        $n++
        Write-Host ("[{0}] {1}  ({2})" -f $sig.Status, $f.FullName, $f.LastWriteTime) -ForegroundColor Yellow
    }
}
if (-not $n) { Write-Host 'Nothing unsigned found.' -ForegroundColor Green } else { Write-Host ("`n{0} unsigned file(s). Installers and game mods are often unsigned, so review each." -f $n) -ForegroundColor Cyan }
'@

$ScriptHidden = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: hidden files and folders in user folders ===" -ForegroundColor Magenta
$roots = foreach ($n in 'Downloads', 'Desktop', 'Documents', 'Pictures', 'Videos', 'Music') { Join-Path $env:USERPROFILE $n }
$items = Get-ChildItem -Path $roots -Recurse -Depth 3 -Force -Attributes Hidden | Where-Object { $_.Name -notmatch '^(desktop\.ini|Thumbs\.db)$' }
if (-not $items) { Write-Host 'No hidden items.' -ForegroundColor Green; return }
$items | Sort-Object LastWriteTime -Descending | Select-Object -First 100 | ForEach-Object {
    $kind = if ($_.PSIsContainer) { 'folder' } else { 'file' }
    Write-Host ("[{0}] {1}  ({2})" -f $kind, $_.FullName, $_.LastWriteTime) -ForegroundColor Yellow
}
'@

$ScriptRenamed = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: renamed executables ===" -ForegroundColor Magenta
$roots = "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents", $env:TEMP, $env:APPDATA, $env:ProgramData
$masq = '(?i)^(cmd|powershell|rundll32|regsvr32|mshta|svchost|taskmgr|conhost|explorer|csrss|lsass|winlogon|dllhost|wscript|cscript|notepad|calc|services|smss|wininit)\.exe$'
$n = 0
Get-ChildItem -Path $roots -Recurse -Depth 3 -Force -File -Include *.exe, *.dll | ForEach-Object {
    $orig = $_.VersionInfo.OriginalFilename
    if ($orig -and $orig -match '\.(exe|dll)$' -and $orig -ne $_.Name -and $_.FullName -notmatch '\\(Microsoft|Packages|WindowsApps|HennyWare)\\') {
        $n++
        $color = if ($orig -match $masq) { 'Red' } else { 'Yellow' }
        Write-Host ("{0}  <- built as {1}" -f $_.FullName, $orig) -ForegroundColor $color
    }
}
if (-not $n) { Write-Host 'No renamed executables found.' -ForegroundColor Green }
else { Write-Host ("`n{0} found. Red = pretending to be a Windows program. Plenty of installers rename themselves legitimately." -f $n) -ForegroundColor Cyan }
'@

$ScriptShadow = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: shadow copies + restore points ===" -ForegroundColor Magenta
Write-Host 'Shadow copies:' -ForegroundColor Cyan
$sc = Get-CimInstance Win32_ShadowCopy
if ($sc) { $sc | Sort-Object InstallDate | ForEach-Object { Write-Host ("  {0}  {1}" -f $_.InstallDate, $_.VolumeName) } } else { Write-Host '  None (never created, or deleted).' -ForegroundColor Yellow }
Write-Host "`nRestore points:" -ForegroundColor Cyan
$rp = Get-ComputerRestorePoint
if ($rp) { $rp | Sort-Object SequenceNumber | ForEach-Object { Write-Host ("  {0}  {1}" -f $_.ConvertToDateTime($_.CreationTime), $_.Description) } } else { Write-Host '  None (or needs Administrator).' -ForegroundColor Yellow }
$dsr = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\SystemRestore').DisableSR
if ($dsr -eq 1) { Write-Host "`nSystem Restore is disabled by policy." -ForegroundColor Red }
'@

$ScriptCleaners = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: cleaner / wiper tools ===" -ForegroundColor Magenta
$rx = '(?i)ccleaner|bleachbit|eraser|privazer|wise ?(disk|registry)? ?cleaner|glary|sdelete|clean ?master|advanced systemcare|bulk ?crap|evidence ?eliminator|history ?eraser|file ?shredder|dban|killdisk'
$any = $false
Write-Host "`nInstalled:" -ForegroundColor Cyan
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
Get-ItemProperty $keys | Where-Object { $_.DisplayName -match $rx } | ForEach-Object { $any = $true; Write-Host ("  {0}  (installed {1})" -f $_.DisplayName, $_.InstallDate) -ForegroundColor Yellow }
Write-Host "`nRunning:" -ForegroundColor Cyan
Get-Process | Where-Object { $_.ProcessName -match $rx } | ForEach-Object { $any = $true; Write-Host ("  {0}" -f $_.ProcessName) -ForegroundColor Yellow }
Write-Host "`nIn prefetch (ran at some point):" -ForegroundColor Cyan
Get-ChildItem "$env:windir\Prefetch" -Filter *.pf -Force | Where-Object { $_.Name -match $rx -or $_.Name -match '^(CIPHER|SDELETE)' } | ForEach-Object {
    $any = $true; Write-Host ("  {0}  last run {1}" -f $_.Name, $_.LastWriteTime) -ForegroundColor Yellow
}
Write-Host "`nFiles in user folders:" -ForegroundColor Cyan
Get-ChildItem -Path "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop", $env:APPDATA, $env:LOCALAPPDATA -Recurse -Depth 3 -Force -File | Where-Object { $_.Name -match $rx } | Select-Object -First 30 | ForEach-Object {
    $any = $true; Write-Host ("  {0}" -f $_.FullName) -ForegroundColor Yellow
}
if (-not $any) { Write-Host "`nNo cleaner tools found." -ForegroundColor Green }
Write-Host "`nNote: cipher.exe /w in prefetch only means the built-in free-space wipe ran. Ask why." -ForegroundColor DarkGray
'@

$ScriptLast3h = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: files changed in the last 3 hours ===" -ForegroundColor Magenta
$cut = (Get-Date).AddHours(-3)
$roots = foreach ($n in 'Downloads', 'Desktop', 'Documents', 'Pictures', 'Videos', 'Music') { Join-Path $env:USERPROFILE $n }
$roots += $env:TEMP, $env:ProgramData, "$env:LOCALAPPDATA\Roblox"
$files = Get-ChildItem -Path $roots -Recurse -Depth 4 -Force -File | Where-Object { $_.LastWriteTime -gt $cut -and $_.FullName -notmatch '\\(Microsoft|Packages|HennyWare)\\' -and $_.Name -notmatch '^hennyware_' } | Sort-Object LastWriteTime -Descending | Select-Object -First 120
if (-not $files) { Write-Host 'Nothing changed. Possible if the PC was just cleaned or has been idle.' -ForegroundColor Yellow; return }
$files | ForEach-Object { Write-Host ("{0}  {1}" -f $_.LastWriteTime, $_.FullName) }
'@

$ScriptPrograms = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: installed programs (newest first) ===" -ForegroundColor Magenta
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
$rx = '(?i)synapse|krnl|fluxus|solara|xeno|jjsploit|script-?ware|celery|sirhurt|autohotkey|auto-?clicker|tinytask|spoof|hwid|injector|executor|cheat engine|process hacker|x64dbg|wireshark|fiddler'
Get-ItemProperty $keys | Where-Object { $_.DisplayName } | Sort-Object { $_.InstallDate } -Descending | ForEach-Object {
    $line = "{0,-10} {1}  {2}" -f $_.InstallDate, $_.DisplayName, $_.DisplayVersion
    if ($_.DisplayName -match $rx) { Write-Host $line -ForegroundColor Yellow } else { Write-Host $line }
}
'@

$ScriptProcList = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: process list with parents (newest first) ===" -ForegroundColor Magenta
$procs = @(Get-CimInstance Win32_Process)
$byId = @{}
foreach ($p in $procs) { $byId[[int]$p.ProcessId] = $p }
$procs | Sort-Object CreationDate -Descending | Select-Object -First 150 | ForEach-Object {
    $parent = $byId[[int]$_.ParentProcessId]
    [pscustomobject]@{ Started = $_.CreationDate; PID = $_.ProcessId; Name = $_.Name; Parent = $(if ($parent) { $parent.Name } else { '(exited)' }); Path = $_.ExecutablePath }
} | Format-Table -AutoSize -Wrap
'@

$ScriptWindows = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: open windows ===" -ForegroundColor Magenta
$rx = '(?i)synapse|krnl|fluxus|solara|xeno|jjsploit|script-?ware|celery|sirhurt|executor|inject|exploit|cheat|hack|autoclick|auto clicker|macro|spoof|hwid|aimbot'
$wins = Get-Process | Where-Object { $_.MainWindowTitle } | Sort-Object ProcessName
foreach ($w in $wins) {
    $hit = ("{0} {1}" -f $w.MainWindowTitle, $w.ProcessName) -match $rx
    Write-Host ("{0,-25} PID {1,-6} {2}" -f $w.ProcessName, $w.Id, $w.MainWindowTitle) -ForegroundColor $(if ($hit) { 'Yellow' } else { 'Gray' })
}
Write-Host ("`n{0} windows. Yellow = title or process name looks like a cheat tool." -f @($wins).Count) -ForegroundColor Cyan
'@

$ScriptCmdLines = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: suspicious command lines ===" -ForegroundColor Magenta
$rx = '(?i)-enc(odedcommand)?\b|FromBase64String|DownloadString|DownloadFile|Invoke-WebRequest|\biwr\b|\biex\b|Invoke-Expression|-w(indowstyle)?\s+hidden|mshta|rundll32.*,|regsvr32.*/i|certutil.*-urlcache|bitsadmin|\\Temp\\.*\.exe|\.lua|loadstring|inject|krnl|solara|xeno|synapse'
$n = 0
foreach ($p in Get-CimInstance Win32_Process) {
    $c = $p.CommandLine
    if (-not $c -or $c -match 'hennyware_' -or $p.ProcessId -eq $PID) { continue }
    if ($c -match $rx) {
        $n++
        if ($c.Length -gt 240) { $c = $c.Substring(0, 240) }
        Write-Host ("{0} (PID {1})" -f $p.Name, $p.ProcessId) -ForegroundColor Yellow
        Write-Host ("      {0}" -f $c) -ForegroundColor DarkGray
    }
}
if (-not $n) { Write-Host 'No suspicious command lines.' -ForegroundColor Green }
'@

$ScriptHwid = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: hardware IDs + spoofer signs ===" -ForegroundColor Magenta
$placeholder = '(?i)^\s*$|to be filled|default string|system serial|^none$|^0+$|123456789|unknown|o\.e\.m|not applicable|^n/a$|^ssn|xxxx'
function Show-Id($label, $value) {
    $v = "$value"
    $bad = ($v -match $placeholder)
    if ($v -and -not $bad) {
        $bytes = [Text.Encoding]::UTF8.GetBytes($v)
        $hash = [Security.Cryptography.SHA256]::Create().ComputeHash($bytes)
        $v = 'SHA256:' + ([BitConverter]::ToString($hash).Replace('-', '').Substring(0, 12))
    }
    Write-Host ("  {0,-26} {1}{2}" -f $label, $(if ($v) { $v } else { '(empty)' }), $(if ($bad) { '   <-- placeholder value' } else { '' })) -ForegroundColor $(if ($bad) { 'Yellow' } else { 'Gray' })
}
Show-Id 'BIOS serial'        (Get-CimInstance Win32_BIOS).SerialNumber
Show-Id 'Baseboard serial'   (Get-CimInstance Win32_BaseBoard).SerialNumber
Show-Id 'Baseboard product'  (Get-CimInstance Win32_BaseBoard).Product
Show-Id 'System UUID'        (Get-CimInstance Win32_ComputerSystemProduct).UUID
Show-Id 'MachineGuid'        (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Cryptography').MachineGuid
Write-Host "`nDisks:" -ForegroundColor Cyan
$disks = Get-CimInstance Win32_DiskDrive
foreach ($d in $disks) { Show-Id $d.Model $d.SerialNumber }
$dupes = $disks | Group-Object SerialNumber | Where-Object { $_.Count -gt 1 -and $_.Name }
if ($dupes) { Write-Host '  Two disks share one serial - a spoofer can cause this.' -ForegroundColor Red }
Write-Host "`nVolume serials:" -ForegroundColor Cyan
Get-CimInstance Win32_LogicalDisk | ForEach-Object { Show-Id $_.DeviceID $_.VolumeSerialNumber }
Write-Host "`nMAC addresses:" -ForegroundColor Cyan
Get-NetAdapter -Physical | ForEach-Object { Show-Id $_.Name $_.MacAddress }
Write-Host "`nMAC overrides in the registry:" -ForegroundColor Cyan
$cls = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}'
$ov = $false
foreach ($k in Get-ChildItem $cls) {
    $p = Get-ItemProperty $k.PSPath
    if ($p.NetworkAddress) {
        $ov = $true
        $macBytes = [Text.Encoding]::UTF8.GetBytes([string]$p.NetworkAddress)
        $macHash = [Security.Cryptography.SHA256]::Create().ComputeHash($macBytes)
        Write-Host ("  {0}: NetworkAddress fingerprint = SHA256:{1}" -f $p.DriverDesc, ([BitConverter]::ToString($macHash).Replace('-', '').Substring(0, 12))) -ForegroundColor Yellow
    }
}
if (-not $ov) { Write-Host '  None.' -ForegroundColor Green }
Write-Host "`nSpoofer-style names (processes, prefetch, user folders):" -ForegroundColor Cyan
$rx = '(?i)spoof|hwid|unban|volumeid|vol(ume)?id|amidewin|afuwin|serial ?chang|macshift|technitium|smbios|hwidchang|trace ?clean'
$hit = $false
Get-Process | Where-Object { $_.ProcessName -match $rx } | ForEach-Object { $hit = $true; Write-Host ("  running: {0}" -f $_.ProcessName) -ForegroundColor Yellow }
Get-ChildItem "$env:windir\Prefetch" -Filter *.pf -Force | Where-Object { $_.Name -match $rx } | ForEach-Object { $hit = $true; Write-Host ("  prefetch: {0}  ({1})" -f $_.Name, $_.LastWriteTime) -ForegroundColor Yellow }
Get-ChildItem "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop" -Recurse -Depth 2 -Force -File | Where-Object { $_.Name -match $rx } | ForEach-Object { $hit = $true; Write-Host ("  file: {0}" -f $_.FullName) -ForegroundColor Yellow }
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }
'@

$ScriptBoot = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: boot + driver policy ===" -ForegroundColor Magenta
Write-Host 'Boot configuration:' -ForegroundColor Cyan
$bcd = bcdedit /enum '{current}' 2>&1
if ($bcd -match 'access is denied|requires elevation') { Write-Host '  Needs Administrator.' -ForegroundColor Red }
else {
    foreach ($l in $bcd) {
        if ($l -match '(?i)testsigning|nointegritychecks|debug|loadoptions|hypervisorlaunchtype|nx\s') {
            $bad = ($l -match '(?i)(testsigning|nointegritychecks|debug)\s+Yes') -or ($l -match '(?i)loadoptions')
            Write-Host ("  {0}" -f $l.Trim()) -ForegroundColor $(if ($bad) { 'Red' } else { 'Gray' })
        }
    }
}
function Show-Reg($label, $path, $name, $badValue) {
    $v = (Get-ItemProperty $path).$name
    $isBad = ($null -ne $v) -and ($v -eq $badValue)
    Write-Host ("  {0,-45} {1}{2}" -f $label, $(if ($null -eq $v) { 'not set' } else { $v }), $(if ($isBad) { '   <-- FLAG' } else { '' })) -ForegroundColor $(if ($isBad) { 'Red' } else { 'Gray' })
}
Write-Host "`nKernel protections:" -ForegroundColor Cyan
Show-Reg 'Vulnerable driver blocklist (0 = off)' 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Config' 'VulnerableDriverBlocklistEnable' 0
Show-Reg 'Memory Integrity / HVCI (1 = on)' 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled' 0
Show-Reg 'Credential/VBS (1 = on)' 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' 'EnableVirtualizationBasedSecurity' 0
$sb = Confirm-SecureBootUEFI
Write-Host ("  {0,-45} {1}{2}" -f 'Secure Boot', $(if ($null -eq $sb) { 'unknown' } else { $sb }), $(if ($sb -eq $false) { '   <-- FLAG' } else { '' })) -ForegroundColor $(if ($sb -eq $false) { 'Red' } else { 'Gray' })
Write-Host "`nTest signing, a disabled blocklist or Secure Boot off all make loading unsigned or vulnerable drivers easier." -ForegroundColor DarkGray
'@

$ScriptVulnDrivers = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: known-vulnerable and odd kernel drivers ===" -ForegroundColor Magenta
$names = '(?i)iqvw64e|iqvw32|RTCore64|RTCore32|gdrv|AsrDrv\d*|dbutil_2_3|capcom|WinRing0|cpuz\d+|ene\.sys|enetechio|ATSZIO|AsIO\d?|asmmap\d*|phymem|inpoutx64|inpout32|BS_Flash64|BS_RCIO64|DirectIo64|kprocesshacker|procexp\d*|MsIo64|mhyprot\d?|eneio64|TdkLib|NTIOLib|echo_driver|zam64|glckio2|gmer|kdmapper|dbk64|dbk32'
Write-Host 'Drivers (running or installed) with known-vulnerable names:' -ForegroundColor Cyan
$hit = $false
foreach ($d in Get-CimInstance Win32_SystemDriver) {
    if ("$($d.Name) $($d.PathName)" -match $names) {
        $hit = $true
        Write-Host ("  [{0}] {1}" -f $d.State, $d.Name) -ForegroundColor Red
        Write-Host ("        {0}" -f $d.PathName) -ForegroundColor DarkGray
    }
}
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`nRunning drivers loaded from outside System32\drivers:" -ForegroundColor Cyan
$hit = $false
foreach ($d in (Get-CimInstance Win32_SystemDriver | Where-Object { $_.State -eq 'Running' -and $_.PathName })) {
    $p = ($d.PathName -replace '^\\\?\?\\', '').Trim('"')
    if ($p -notmatch '(?i)\\windows\\system32\\(drivers|DriverStore)|\\windows\\system32\\drivers|\\DriverStore\\') {
        $hit = $true
        $sig = if (Test-Path -LiteralPath $p) { (Get-AuthenticodeSignature -LiteralPath $p).Status } else { 'n/a' }
        Write-Host ("  [{0}] {1}  ->  {2}" -f $sig, $d.Name, $p) -ForegroundColor Yellow
    }
}
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }

Write-Host "`n.sys files with those names on disk:" -ForegroundColor Cyan
$hit = $false
Get-ChildItem -Path "$env:windir\System32\drivers", $env:TEMP, "$env:windir\Temp", $env:ProgramData, "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop" -Recurse -Depth 3 -Force -File -Filter *.sys | Where-Object { $_.Name -match $names } | ForEach-Object {
    $hit = $true; Write-Host ("  {0}  ({1})" -f $_.FullName, $_.LastWriteTime) -ForegroundColor Red
}
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }
Write-Host "`nNote: some of these (CPU-Z, ThrottleStop style tools) are legit hardware software. Ask why it is there." -ForegroundColor DarkGray
'@

$ScriptHid = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: mouse, keyboard and HID devices ===" -ForegroundColor Magenta
$rx = '(?i)arduino|teensy|pro ?micro|leonardo|raspberry|pico|esp32|cronus|xim|makcu|kmbox|ch340|ch9102|vid_2341|vid_16c0|vid_2e8a|vid_1a86|vid_1b4f'
$devs = Get-PnpDevice -PresentOnly -Class Mouse, Keyboard, HIDClass
foreach ($d in ($devs | Sort-Object FriendlyName)) {
    $hit = ("{0} {1}" -f $d.FriendlyName, $d.InstanceId) -match $rx
    Write-Host ("{0}{1}" -f $d.FriendlyName, $(if ($hit) { '   <-- microcontroller / input-emulator hardware' } else { '' })) -ForegroundColor $(if ($hit) { 'Red' } else { 'Gray' })
    if ($hit) { Write-Host ("      {0}" -f $d.InstanceId) -ForegroundColor DarkGray }
}
Write-Host "`nDevices that ever connected as USB serial / composite (can emulate a mouse):" -ForegroundColor Cyan
$ser = Get-PnpDevice -Class Ports | Where-Object { $_.FriendlyName -match $rx -or $_.InstanceId -match $rx }
if ($ser) { $ser | ForEach-Object { Write-Host ("  {0}  [{1}]" -f $_.FriendlyName, $_.Status) -ForegroundColor Yellow } } else { Write-Host '  None.' -ForegroundColor Green }
'@

$ScriptDefEvents = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Defender event history ===" -ForegroundColor Magenta
$ev = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 5007, 5001, 5008, 1116, 1117, 1118, 1119 } -MaxEvents 120
if (-not $ev) { Write-Host 'No events found (log cleared, or run as Administrator).' -ForegroundColor Yellow; return }
$names = @{ 5007 = 'Setting changed'; 5001 = 'Real-time protection OFF'; 5008 = 'Engine failure'; 1116 = 'Threat detected'; 1117 = 'Threat action taken'; 1118 = 'Action failed'; 1119 = 'Action critically failed' }
foreach ($e in $ev) {
    $color = if ($e.Id -in 5001, 1116, 1119) { 'Red' } elseif ($e.Id -eq 5007) { 'Yellow' } else { 'Gray' }
    Write-Host ("{0}  [{1}] {2}" -f $e.TimeCreated, $e.Id, $names[[int]$e.Id]) -ForegroundColor $color
    if ($e.Id -eq 5007) {
        ($e.Message -split "`n") | Where-Object { $_ -match 'Exclusions|New value' } | Select-Object -First 2 | ForEach-Object { Write-Host ("      {0}" -f $_.Trim()) -ForegroundColor DarkGray }
    }
    elseif ($e.Id -in 1116, 1117) {
        ($e.Message -split "`n") | Where-Object { $_ -match 'Name:|Path:' } | Select-Object -First 2 | ForEach-Object { Write-Host ("      {0}" -f $_.Trim()) -ForegroundColor DarkGray }
    }
}
'@

$ScriptAdapters = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: adapters, proxy and VPN ===" -ForegroundColor Magenta
Write-Host 'Adapters:' -ForegroundColor Cyan
Get-NetAdapter | Select-Object Name, InterfaceDescription, Status, MacAddress, LinkSpeed | Format-Table -AutoSize -Wrap
Write-Host 'IP configuration:' -ForegroundColor Cyan
Get-NetIPConfiguration | Where-Object { $_.IPv4Address } | ForEach-Object {
    Write-Host ("  {0}: {1}  gateway {2}  dns {3}" -f $_.InterfaceAlias, $_.IPv4Address.IPAddress, $_.IPv4DefaultGateway.NextHop, ($_.DNSServer.ServerAddresses -join ', '))
}
Write-Host "`nProxy settings:" -ForegroundColor Cyan
$ie = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
Write-Host ("  ProxyEnable {0}  ProxyServer {1}  AutoConfigURL {2}" -f $ie.ProxyEnable, $ie.ProxyServer, $ie.AutoConfigURL) -ForegroundColor $(if ($ie.ProxyEnable -eq 1 -or $ie.AutoConfigURL) { 'Yellow' } else { 'Gray' })
netsh winhttp show proxy | Select-Object -Skip 1 | ForEach-Object { Write-Host "  $_" }
Write-Host "`nVPN / tunnel software:" -ForegroundColor Cyan
$rx = '(?i)vpn|wireguard|tap-windows|openvpn|nord|proton|express|mullvad|warp|tailscale|zerotier|hamachi|radmin|tunnel|tun\b'
$hit = $false
Get-NetAdapter -IncludeHidden | Where-Object { $_.InterfaceDescription -match $rx } | ForEach-Object { $hit = $true; Write-Host ("  adapter: {0} [{1}]" -f $_.InterfaceDescription, $_.Status) -ForegroundColor Yellow }
Get-Process | Where-Object { $_.ProcessName -match $rx } | ForEach-Object { $hit = $true; Write-Host ("  process: {0}" -f $_.ProcessName) -ForegroundColor Yellow }
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }
'@

$ScriptFirewall = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: firewall rules ===" -ForegroundColor Magenta
Write-Host 'Profiles:' -ForegroundColor Cyan
Get-NetFirewallProfile | ForEach-Object { Write-Host ("  {0,-8} enabled: {1}" -f $_.Name, $_.Enabled) -ForegroundColor $(if (-not $_.Enabled) { 'Red' } else { 'Gray' }) }
Write-Host "`nEnabled BLOCK rules:" -ForegroundColor Cyan
$n = 0
foreach ($r in (Get-NetFirewallRule -Enabled True -Action Block)) {
    $app = ($r | Get-NetFirewallApplicationFilter).Program
    $n++
    $isRoblox = ("$($r.DisplayName) $app") -match '(?i)roblox'
    Write-Host ("  {0}  [{1}]  {2}" -f $r.DisplayName, $r.Direction, $app) -ForegroundColor $(if ($isRoblox) { 'Red' } else { 'Yellow' })
}
if (-not $n) { Write-Host '  None.' -ForegroundColor Green }
Write-Host "`nAllow rules for programs in user / temp folders:" -ForegroundColor Cyan
$n = 0
foreach ($f in (Get-NetFirewallApplicationFilter | Where-Object { $_.Program -match '(?i)\\Users\\|\\Temp\\|\\AppData\\|\\ProgramData\\' })) {
    $r = $f | Get-NetFirewallRule
    if ($r.Enabled -eq 'True' -and $r.Action -eq 'Allow') {
        $n++
        if ($n -le 60) { Write-Host ("  {0}  [{1}]  {2}" -f $r.DisplayName, $r.Direction, $f.Program) -ForegroundColor Gray }
    }
}
if (-not $n) { Write-Host '  None.' -ForegroundColor Green }
'@

$ScriptListening = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: listening ports ===" -ForegroundColor Magenta
$procs = @{}
Get-Process | ForEach-Object { $procs[[int]$_.Id] = $_ }
Get-NetTCPConnection -State Listen | Where-Object { $_.LocalAddress -notmatch '^(::1|127\.)' } | Sort-Object LocalPort | ForEach-Object {
    $p = $procs[[int]$_.OwningProcess]
    [pscustomobject]@{ Port = $_.LocalPort; Address = $_.LocalAddress; Process = $p.ProcessName; Path = $p.Path }
} | Where-Object { $_.Process -notmatch '^(System|svchost|lsass|services|wininit|spoolsv)$' } | Format-Table -AutoSize -Wrap
Write-Host 'System and svchost listeners are hidden. Anything left is a program waiting for outside connections.' -ForegroundColor DarkGray
'@

$ScriptWmi = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: WMI persistence ===" -ForegroundColor Magenta
$any = $false
foreach ($cls in '__EventFilter', 'CommandLineEventConsumer', 'ActiveScriptEventConsumer', '__FilterToConsumerBinding') {
    $objs = Get-CimInstance -Namespace root\subscription -ClassName $cls
    if (-not $objs) { continue }
    foreach ($o in $objs) {
        if ($o.Name -in 'SCM Event Log Filter', 'SCM Event Log Consumer') { continue }
        $any = $true
        Write-Host ("[{0}] {1}" -f $cls, $o.Name) -ForegroundColor Yellow
        foreach ($f in 'Query', 'CommandLineTemplate', 'ExecutablePath', 'ScriptText', 'Filter', 'Consumer') {
            if ($o.$f) { Write-Host ("      {0}: {1}" -f $f, $o.$f) -ForegroundColor DarkGray }
        }
    }
}
if (-not $any) { Write-Host 'No WMI event subscriptions found.' -ForegroundColor Green }
'@

$ScriptWinlogon = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: Winlogon, AppInit and IFEO hijacks ===" -ForegroundColor Magenta
function Show-Val($label, $value, $expected) {
    $ok = ("$value".Trim().ToLower() -eq $expected.ToLower())
    Write-Host ("  {0,-12} {1}{2}" -f $label, $value, $(if (-not $ok) { '   <-- differs from default' } else { '' })) -ForegroundColor $(if ($ok) { 'Gray' } else { 'Red' })
}
$wl = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
Write-Host 'Winlogon:' -ForegroundColor Cyan
Show-Val 'Shell' $wl.Shell 'explorer.exe'
Show-Val 'Userinit' $wl.Userinit 'C:\Windows\system32\userinit.exe,'
Write-Host "`nAppInit DLLs:" -ForegroundColor Cyan
$ai = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows'
Write-Host ("  AppInit_DLLs = '{0}'   LoadAppInit_DLLs = {1}" -f $ai.AppInit_DLLs, $ai.LoadAppInit_DLLs) -ForegroundColor $(if ($ai.AppInit_DLLs) { 'Red' } else { 'Gray' })
Write-Host "`nImage File Execution Options debuggers:" -ForegroundColor Cyan
$hit = $false
foreach ($k in Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options') {
    $p = Get-ItemProperty $k.PSPath
    if ($p.Debugger -or $p.GlobalFlag) { $hit = $true; Write-Host ("  {0}: Debugger={1} GlobalFlag={2}" -f $k.PSChildName, $p.Debugger, $p.GlobalFlag) -ForegroundColor Red }
}
if (-not $hit) { Write-Host '  None.' -ForegroundColor Green }
Write-Host "`nAppCertDlls:" -ForegroundColor Cyan
$ac = Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\AppCertDlls'
if ($ac) { $ac | ForEach-Object { Write-Host ("  {0}" -f $_.Name) -ForegroundColor Red } } else { Write-Host '  None.' -ForegroundColor Green }
'@

$ScriptSvcEvents = @'
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "`n=== HennyWare: services and drivers installed (last 60 days) ===" -ForegroundColor Magenta
$ev = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 7045; StartTime = (Get-Date).AddDays(-60) } -MaxEvents 150
if (-not $ev) { Write-Host 'None found (log may have been cleared).' -ForegroundColor Yellow; return }
foreach ($e in $ev) {
    $name = $e.Properties[0].Value
    $path = $e.Properties[1].Value
    $type = $e.Properties[2].Value
    $kernel = "$type" -match '(?i)kernel'
    $odd = ($path -notmatch '(?i)\\windows\\') -or $kernel
    Write-Host ("{0}  {1}  [{2}]" -f $e.TimeCreated, $name, $type) -ForegroundColor $(if ($kernel) { 'Red' } elseif ($odd) { 'Yellow' } else { 'Gray' })
    Write-Host ("      {0}" -f $path) -ForegroundColor DarkGray
}
Write-Host "`nRed = a kernel driver was installed. Cheats that need kernel access show up here." -ForegroundColor Cyan
'@


# ==============================================================================
# CHECK LIST
# ==============================================================================

function New-Check {
    param($Name, $Desc, $Category, $Code, [switch]$Slow, [switch]$Advisory)
    return @{ Name = $Name; Desc = $Desc; Category = $Category; Command = $Code; Slow = [bool]$Slow; Advisory = [bool]$Advisory }
}

$ToolData = @(
    # Roblox
    (New-Check "Install + Signatures"  "Checks Roblox files for unsigned or odd DLLs"      "Roblox" $ScriptInstall),
    (New-Check "Loaded Modules"        "Lists unusual modules inside running Roblox"       "Roblox" $ScriptModules),
    (New-Check "Roblox Log Review"     "Log timeline, keyword hits, user IDs seen"         "Roblox" $ScriptLogs),
    (New-Check "Executor Leftovers"    "Scans common folders for executor / injector names" "Roblox" $ScriptExecutors -Slow),
    (New-Check "Macro / Clicker Scan"  "Finds AutoHotkey, auto-clickers, macro software"   "Roblox" $ScriptMacro),

    # Execution history
    (New-Check "Recent Executions"     "Last programs run, read from the BAM registry"     "Execution" $ScriptBam),
    (New-Check "Prefetch History"      "Programs run and when, plus wipe signs"            "Execution" $ScriptPrefetch),
    (New-Check "UserAssist"            "Programs launched from Explorer, run counts"       "Execution" $ScriptUserAssist),
    (New-Check "Log Tamper Check"      "Cleared event logs, uptime and install date"       "Execution" $ScriptTamper),

    # Files
    (New-Check "Recent Downloads"      "Programs and scripts from the last 14 days"        "Files" $ScriptDownloads),
    (New-Check "USN Deletes"           "Deleted .exe / .dll / .lua files from the journal" "Files" $ScriptUsn -Slow),
    (New-Check "Recycle Bin"           "Bin contents with delete times and last-emptied"   "Files" $ScriptRecycle),
    (New-Check "Recent Files"          "Recently opened files, spots a cleared history"    "Files" $ScriptRecent),

    # System
    (New-Check "System Info"           "Windows, hardware, boot time and drives"           "System" $ScriptSysInfo),
    (New-Check "Defender + Exclusions" "AV status, hidden exclusions, past detections"     "System" $ScriptDefender),
    (New-Check "VM Check"              "Looks for virtual machine signs"                   "System" $ScriptVm),
    (New-Check "Process Signatures"    "Running programs without a valid signature"        "System" $ScriptProcSigs),
    (New-Check "USB History"           "Every USB storage device this PC has seen"         "System" $ScriptUsb),

    # Network
    (New-Check "Connections + Remote"  "Open connections and remote-access software"       "Network" $ScriptConnections),
    (New-Check "DNS + Hosts"           "Script hub domains in cache, hosts file edits"     "Network" $ScriptDns),
    (New-Check "Network History"       "Past networks and phone-hotspot signs"             "Network" $ScriptNetHistory),

    # Persistence
    (New-Check "Startup Items"         "Run keys and startup folders with signatures"      "Persistence" $ScriptStartup),
    (New-Check "Scheduled Tasks"       "Non-Microsoft tasks and what they launch"          "Persistence" $ScriptTasks),
    (New-Check "Services + Drivers"    "Odd services, unsigned and new drivers"            "Persistence" $ScriptServices),

    # Added from checks2.ps1
    # Roblox
    (New-Check "FastFlags + Mods"          "Reviews Roblox FastFlags and bootstrapper modifications" "Roblox" $ScriptFlags),
    (New-Check "Reinstall Timeline"        "Roblox version, cache and log timeline"                    "Roblox" $ScriptReinstall),
    (New-Check "Script Content Scan"       "Searches user folders for executor-style script patterns"   "Roblox" $ScriptScriptScan -Slow),
    (New-Check "Browser Keyword History"   "Shows only browser URLs matching executor-related terms"    "Roblox" $ScriptBrowser -Slow),

    # Execution
    (New-Check "Amcache Inventory"         "Programs recorded by Windows, including missing files"      "Execution" $ScriptAmcache -Slow),
    (New-Check "ShimCache"                 "AppCompatCache file-path records"                            "Execution" $ScriptShim),
    (New-Check "PCA Launch Log"            "Windows Program Compatibility Assistant launch records"    "Execution" $ScriptPca),
    (New-Check "PowerShell History"        "Flags possible cleanup commands and shows recent commands"  "Execution" $ScriptPsHistory),
    (New-Check "Installed Programs"        "Installed application inventory with relevant names flagged" "Execution" $ScriptPrograms),
    (New-Check "Process Tree"              "Running processes with parent process and path"             "Execution" $ScriptProcList),
    (New-Check "Open Windows"              "Visible app windows with relevant titles flagged"            "Execution" $ScriptWindows),
    (New-Check "Command Line Review"       "Flags suspicious process command-line patterns"             "Execution" $ScriptCmdLines),

    # Files
    (New-Check "Download Origins"          "Reads Mark-of-the-Web download source metadata"              "Files" $ScriptOrigins -Slow),
    (New-Check "Temp Unsigned Files"       "Unsigned EXE, DLL and SYS files in common folders"           "Files" $ScriptTempExes -Slow),
    (New-Check "Hidden User Files"         "Lists hidden files and folders in user directories"          "Files" $ScriptHidden -Slow),
    (New-Check "Renamed Executables"       "Compares executable names with embedded original filenames" "Files" $ScriptRenamed -Slow),
    (New-Check "Cleaner / Wiper Tools"     "Looks for cleaner utilities in installed apps and artifacts" "Files" $ScriptCleaners),
    (New-Check "Recent File Changes"       "Files modified in the last three hours"                      "Files" $ScriptLast3h -Slow),

    # System
    (New-Check "Forensic Settings"         "Checks Windows logging and execution-history settings"       "System" $ScriptForensicSettings),
    (New-Check "HWID Spoof Indicators"     "Checks hardware-ID placeholders, duplicates and overrides"  "System" $ScriptHwid),
    (New-Check "Boot + Driver Policy"      "Checks boot flags, Secure Boot and kernel protections"        "System" $ScriptBoot),
    (New-Check "Vulnerable Driver Scan"    "Looks for known vulnerable or unusual driver names"          "System" $ScriptVulnDrivers -Slow),
    (New-Check "HID Device Review"         "Reviews connected input and USB-serial device names"         "System" $ScriptHid),
    (New-Check "Defender Event History"    "Reviews Defender setting changes and detection events"      "System" $ScriptDefEvents),
    (New-Check "Shadow Copies + Restore"  "Lists restore points and Volume Shadow Copies"                "System" $ScriptShadow),

    # Network
    (New-Check "Adapters + Proxy + VPN"    "Reviews adapters, IP configuration, proxy and VPN indicators" "Network" $ScriptAdapters),
    (New-Check "Firewall Rules"            "Reviews firewall profiles and selected allow/block rules"    "Network" $ScriptFirewall),
    (New-Check "Listening Ports"           "Lists non-loopback listening ports and owning processes"     "Network" $ScriptListening),

    # Persistence
    (New-Check "WMI Persistence"           "Reviews WMI event filters and consumers"                      "Persistence" $ScriptWmi),
    (New-Check "Winlogon + DLL Hijacks"    "Checks Winlogon, AppInit, IFEO and AppCertDlls settings"       "Persistence" $ScriptWinlogon),
    (New-Check "Service Install Events"    "Reviews service and driver installation events from 60 days"  "Persistence" $ScriptSvcEvents),

    # Additional authorized account and system reviews
    (New-Check "Voluntary Account Review" "Owner-presented Discord and Roblox account review; no credential scraping" "Account Review" $ScriptAccountReview -Advisory),
    (New-Check "Windows Security Baseline" "Reviews Defender, firewall, Secure Boot and BitLocker status" "System" $ScriptSecurityBaseline),
    (New-Check "Remote Access Review" "Lists common remote-access apps and Remote Desktop configuration" "System" $ScriptRemoteAccess),
    (New-Check "Local Accounts + Admins" "Reviews local user accounts and local Administrators membership" "System" $ScriptLocalAdmins)
)

# ==============================================================================
# ENGINE (V7): severity labels, in-app runner, report builders
# >>> HENNYWARE V7 ENGINE >>>
# ==============================================================================

$script:Severity = @{
    High    = @{ Label = 'HIGH';    Color = '#FF5470'; Soft = '#33FF5470'; Help = 'Strong indicator - review closely' }
    Review  = @{ Label = 'REVIEW';  Color = '#F2B84B'; Soft = '#33F2B84B'; Help = 'Worth a look' }
    Info    = @{ Label = 'INFO';    Color = '#5CE1E6'; Soft = '#335CE1E6'; Help = 'Information only' }
    OK      = @{ Label = 'OK';      Color = '#35C58A'; Soft = '#3335C58A'; Help = 'Nothing flagged by this check' }
    NotRun  = @{ Label = 'NOT RUN'; Color = '#6E5890'; Soft = '#266E5890'; Help = 'Not run yet' }
    Running = @{ Label = 'RUNNING'; Color = '#FF4FA3'; Soft = '#33FF4FA3'; Help = 'Running now' }
}

$script:ConsoleHex = @{
    Red = '#FF5470'; Yellow = '#F2B84B'; DarkYellow = '#D9A441'; Green = '#35C58A'
    Cyan = '#5CE1E6'; Magenta = '#FF6FB5'; DarkGray = '#9B86B8'; Gray = '#D6C7E6'; White = '#F6E8FF'
}

$script:results = @{}

function Get-LineSeverity {
    param([string]$Text, [string]$Color)
    $t = "$Text".Trim()
    if (-not $t) { return 'Info' }
    switch ($Color) {
        'Red' {
            if ($t -match '(?i)needs? administrator|as administrator|unavailable|could not|access denied|not readable|requires elevation|file not found|no .*readable|no .* found|no .* returned') { return 'Info' }
            return 'High'
        }
        'Yellow' {
            if ($t -match '(?i)cleared|wiped|deleted|disabled by policy') { return 'Review' }
            if ($t -match '(?i)\b(not running|not installed|not found|unavailable|needs? administrator|run as administrator)\b') { return 'Info' }
            if ($t -match '(?i)^(no .*found|none found|no matching|no .* returned|no .*readable)') { return 'Info' }
            return 'Review'
        }
        'DarkYellow' { return 'Review' }
        'Green' { return 'OK' }
        default { return 'Info' }
    }
}

function Get-RunSeverity {
    param($Run)
    if ($Run.Tool.Advisory -and $Run.High -eq 0) { return 'Info' }
    if ($Run.High -gt 0) { return 'High' }
    if ($Run.Review -gt 0) { return 'Review' }
    if ($Run.OK -gt 0) { return 'OK' }
    return 'Info'
}

function ConvertTo-HtmlText {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    return $Text.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;')
}

function Get-OrderedResults {
    $order = @{ High = 0; Review = 1; Info = 2; OK = 3 }
    $list = @()
    foreach ($t in $ToolData) {
        if ($script:results.ContainsKey($t.Name)) { $list += $script:results[$t.Name] }
    }
    return @($list | Sort-Object @{ Expression = { $order[$_.Severity] } }, @{ Expression = { $_.Name } })
}

function Get-NotRunChecks {
    return @($ToolData | Where-Object { -not $script:results.ContainsKey($_.Name) })
}

function New-ReportText {
    $ordered = @(Get-OrderedResults)
    $counts = @{ High = 0; Review = 0; Info = 0; OK = 0 }
    foreach ($r in $ordered) { $counts[$r.Severity]++ }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('=' * 78)
    [void]$sb.AppendLine('HENNYWARE V7 REPORT - Made by sloppyhenny')
    [void]$sb.AppendLine('=' * 78)
    [void]$sb.AppendLine(("Generated : {0}" -f (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')))
    [void]$sb.AppendLine(("Computer  : {0}    User: {1}" -f $env:COMPUTERNAME, $env:USERNAME))
    [void]$sb.AppendLine(("Admin     : {0}" -f $(if ($isAdmin) { 'YES' } else { 'NO (some checks need it)' })))
    [void]$sb.AppendLine(("Checks run: {0} of {1}" -f $ordered.Count, @($ToolData).Count))
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('SUMMARY')
    foreach ($k in 'High', 'Review', 'Info', 'OK') {
        [void]$sb.AppendLine(("  {0,-7}: {1}" -f $script:Severity[$k].Label, $counts[$k]))
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('SEVERITY GUIDE')
    foreach ($k in 'High', 'Review', 'Info', 'OK') {
        [void]$sb.AppendLine(("  {0,-7}= {1}" -f $script:Severity[$k].Label, $script:Severity[$k].Help))
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('CHECK SUMMARY')
    foreach ($r in $ordered) {
        [void]$sb.AppendLine(("  [{0,-6}] {1,-32} {2,-14} {3,5}s" -f $script:Severity[$r.Severity].Label, $r.Name, $r.Category, $r.Duration))
    }
    $notRun = @(Get-NotRunChecks)
    if ($notRun.Count -gt 0) {
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine('NOT RUN IN THIS REPORT')
        foreach ($t in $notRun) {
            [void]$sb.AppendLine(("  {0}{1}" -f $t.Name, $(if ($t.Slow) { '  (slow check)' } else { '' })))
        }
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('DETAILS')
    foreach ($r in $ordered) {
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine('=' * 78)
        [void]$sb.AppendLine(("  [{0}] {1}   ({2}, {3}s)" -f $script:Severity[$r.Severity].Label, $r.Name, $r.Category, $r.Duration))
        [void]$sb.AppendLine(("  {0}" -f $r.Desc))
        [void]$sb.AppendLine(('-' * 78))
        if ($r.Lines.Count -eq 0) { [void]$sb.AppendLine('(no output)') }
        foreach ($l in $r.Lines) { [void]$sb.AppendLine($l.Text) }
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('=' * 78)
    [void]$sb.AppendLine('DISCLAIMER')
    [void]$sb.AppendLine('Flagged results are leads for manual review, not proof of cheating.')
    [void]$sb.AppendLine('This report can contain private activity and device details. Review it before sharing.')
    [void]$sb.AppendLine('Reports are saved locally. HennyWare does not upload anything.')
    return $sb.ToString()
}

function New-ReportHtml {
    $ordered = @(Get-OrderedResults)
    $counts = @{ High = 0; Review = 0; Info = 0; OK = 0 }
    foreach ($r in $ordered) { $counts[$r.Severity]++ }
    $sevStyle = @{
        High   = @{ Bg = '#ffe1e6'; Fg = '#b3163a' }
        Review = @{ Bg = '#fff1d6'; Fg = '#8a5a00' }
        Info   = @{ Bg = '#dff5f7'; Fg = '#0f5f68' }
        OK     = @{ Bg = '#dcf5e9'; Fg = '#136b4a' }
    }
    $lineClass = @{ Red = 'ln-red'; Yellow = 'ln-yellow'; DarkYellow = 'ln-yellow'; Green = 'ln-green'; Cyan = 'ln-cyan'; Magenta = 'ln-magenta'; DarkGray = 'ln-dim'; Gray = 'ln'; White = 'ln' }
    $h = New-Object System.Text.StringBuilder
    [void]$h.AppendLine('<!doctype html>')
    [void]$h.AppendLine('<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">')
    [void]$h.AppendLine('<title>HennyWare V7 Report</title>')
    [void]$h.AppendLine('<style>')
    [void]$h.AppendLine('*{box-sizing:border-box}')
    [void]$h.AppendLine("body{font-family:'Segoe UI',Arial,sans-serif;background:#f4f6fb;color:#16202e;margin:0;padding:28px 18px}")
    [void]$h.AppendLine('.wrap{max-width:1040px;margin:0 auto}')
    [void]$h.AppendLine('h1{margin:0 0 6px;font-size:28px;color:#1b1030}')
    [void]$h.AppendLine('.sub{color:#5d6b80;font-size:13px;margin:0 0 18px;line-height:1.6}')
    [void]$h.AppendLine('.card{background:#fff;border:1px solid #dde3ee;border-radius:10px;padding:16px 18px;margin:0 0 14px}')
    [void]$h.AppendLine('.sum{display:flex;gap:8px;flex-wrap:wrap}')
    [void]$h.AppendLine('.pill{border-radius:999px;padding:5px 14px;font-weight:700;font-size:12px;letter-spacing:.03em}')
    [void]$h.AppendLine('.pill b{font-size:16px;margin-left:7px}')
    [void]$h.AppendLine('table{width:100%;border-collapse:collapse;font-size:13px}')
    [void]$h.AppendLine('th,td{text-align:left;padding:8px 9px;border-bottom:1px solid #e6eaf2;vertical-align:top}')
    [void]$h.AppendLine('th{color:#5d6b80;font-size:11px;text-transform:uppercase;letter-spacing:.05em}')
    [void]$h.AppendLine('td a{color:#3b2a63;text-decoration:none;font-weight:600}')
    [void]$h.AppendLine('td a:hover{text-decoration:underline}')
    [void]$h.AppendLine('.badge{display:inline-block;border-radius:999px;padding:3px 10px;font-size:11px;font-weight:700;letter-spacing:.03em;white-space:nowrap}')
    [void]$h.AppendLine('.chk-head{display:flex;flex-wrap:wrap;align-items:center;gap:8px;margin-bottom:4px}')
    [void]$h.AppendLine('.chk-name{font-size:16px;font-weight:700;color:#1b1030}')
    [void]$h.AppendLine('.chk-meta{font-size:12px;color:#5d6b80}')
    [void]$h.AppendLine('.chk-desc{font-size:12px;color:#5d6b80;margin:2px 0 0}')
    [void]$h.AppendLine("pre{white-space:pre-wrap;word-break:break-word;background:#0f0b18;color:#e9def5;padding:14px 16px;border-radius:8px;font:12px/1.55 Consolas,'Courier New',monospace;margin:10px 0 0}")
    [void]$h.AppendLine('.ln{color:#d6c7e6} .ln-red{color:#ff7b8f;font-weight:600} .ln-yellow{color:#f2c35b} .ln-green{color:#4cd49a} .ln-cyan{color:#63dbe0} .ln-magenta{color:#ff6fb5} .ln-dim{color:#9b86b8}')
    [void]$h.AppendLine('.foot{color:#5d6b80;font-size:12px;line-height:1.7}')
    [void]$h.AppendLine('@media print{body{background:#fff;padding:0}.card{break-inside:avoid;border-color:#ccd3e0}}')
    [void]$h.AppendLine('</style></head><body><div class="wrap">')
    [void]$h.AppendLine('<h1>HennyWare V7 Report</h1>')
    [void]$h.AppendLine(('<div class="sub">Generated <b>{0}</b> &nbsp;|&nbsp; Computer <b>{1}</b> &nbsp;|&nbsp; User <b>{2}</b> &nbsp;|&nbsp; Admin <b>{3}</b></div>' -f (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'), (ConvertTo-HtmlText $env:COMPUTERNAME), (ConvertTo-HtmlText $env:USERNAME), $(if ($isAdmin) { 'YES' } else { 'NO' })))
    [void]$h.AppendLine('<div class="card"><div class="sum">')
    foreach ($k in 'High', 'Review', 'Info', 'OK') {
        [void]$h.AppendLine(('<span class="pill" style="background:{0};color:{1}">{2}<b>{3}</b></span>' -f $sevStyle[$k].Bg, $sevStyle[$k].Fg, $script:Severity[$k].Label, $counts[$k]))
    }
    [void]$h.AppendLine(('</div><div class="sub" style="margin:12px 0 0">Checks run: <b>{0}</b> of {1}. HIGH = strong indicator, REVIEW = worth a look, INFO = information only, OK = nothing flagged.</div></div>' -f $ordered.Count, @($ToolData).Count))
    [void]$h.AppendLine('<div class="card"><table><thead><tr><th>Severity</th><th>Check</th><th>Category</th><th>Time</th><th>Findings</th></tr></thead><tbody>')
    $idx = 0
    foreach ($r in $ordered) {
        $idx++
        $st = $sevStyle[$r.Severity]
        [void]$h.AppendLine(('<tr><td><span class="badge" style="background:{0};color:{1}">{2}</span></td><td><a href="#chk{3}">{4}</a></td><td>{5}</td><td>{6}s</td><td>HIGH {7} / REVIEW {8} / INFO {9} / OK {10}</td></tr>' -f $st.Bg, $st.Fg, $script:Severity[$r.Severity].Label, $idx, (ConvertTo-HtmlText $r.Name), (ConvertTo-HtmlText $r.Category), $r.Duration, $r.High, $r.Review, $r.Info, $r.OK))
    }
    [void]$h.AppendLine('</tbody></table></div>')
    $notRun = @(Get-NotRunChecks)
    if ($notRun.Count -gt 0) {
        [void]$h.AppendLine('<div class="card"><div class="chk-name" style="font-size:14px;margin-bottom:6px">Not run in this report</div><div class="sub" style="margin:0">')
        $names = @()
        foreach ($t in $notRun) { $names += ((ConvertTo-HtmlText $t.Name) + $(if ($t.Slow) { ' <span style="color:#8a5a00">(slow)</span>' } else { '' })) }
        [void]$h.AppendLine(($names -join ' &nbsp;&middot;&nbsp; '))
        [void]$h.AppendLine('</div></div>')
    }
    $idx = 0
    foreach ($r in $ordered) {
        $idx++
        $st = $sevStyle[$r.Severity]
        [void]$h.AppendLine(('<div class="card" id="chk{0}"><div class="chk-head"><span class="badge" style="background:{1};color:{2}">{3}</span> <span class="chk-name">{4}</span> <span class="chk-meta">{5} &middot; {6}s &middot; HIGH {7} / REVIEW {8} / INFO {9} / OK {10}</span></div><div class="chk-desc">{11}</div><pre>' -f $idx, $st.Bg, $st.Fg, $script:Severity[$r.Severity].Label, (ConvertTo-HtmlText $r.Name), (ConvertTo-HtmlText $r.Category), $r.Duration, $r.High, $r.Review, $r.Info, $r.OK, (ConvertTo-HtmlText $r.Desc)))
        if ($r.Lines.Count -eq 0) { [void]$h.AppendLine('<span class="ln-dim">(no output)</span>') }
        foreach ($l in $r.Lines) {
            $cls = $lineClass[$l.Color]; if (-not $cls) { $cls = 'ln' }
            $txt = ConvertTo-HtmlText $l.Text
            if ($txt.Length -eq 0) { continue }
            [void]$h.AppendLine(('<span class="{0}">{1}</span>' -f $cls, $txt))
        }
        [void]$h.AppendLine('</pre></div>')
    }
    [void]$h.AppendLine('<div class="card foot"><b>Disclaimer.</b> Flagged results are leads for manual review, not proof of cheating. This report can contain private activity and device details; review it before sharing. Reports are saved locally. HennyWare does not upload anything.</div>')
    [void]$h.AppendLine('</div></body></html>')
    return $h.ToString()
}

$script:RunnerWrapper = @'
param($CheckCode)
$global:ProgressPreference = 'SilentlyContinue'
$global:PSModuleAutoLoadingPreference = 'All'
function global:Write-Host {
    param(
        [Parameter(Position = 0, ValueFromPipeline = $true)] $Object,
        [ConsoleColor]$ForegroundColor = [ConsoleColor]::Gray,
        [ConsoleColor]$BackgroundColor,
        [switch]$NoNewline,
        [switch]$Separator,
        [Parameter(ValueFromRemainingArguments = $true)] $Rest
    )
    process {
        $text = ''
        if ($null -ne $Object) {
            if ($Object -is [array]) { $text = ($Object | ForEach-Object { [string]$_ }) -join ' ' }
            else { $text = [string]$Object }
        }
        if ($Rest -and @($Rest).Count -gt 0) {
            $text = ($text + ' ' + ((@($Rest) | ForEach-Object { [string]$_ }) -join ' ')).Trim()
        }
        foreach ($line in ($text -split "`r?`n")) {
            $HWSync.Queue.Enqueue(@{ Text = $line; Color = $ForegroundColor.ToString() })
        }
    }
}
try {
    $out = & ([scriptblock]::Create($CheckCode)) 2>&1 | Out-String -Width 240
    if ($out) {
        foreach ($line in ($out -split "`r?`n")) {
            if ($line.Trim().Length -eq 0) { continue }
            $HWSync.Queue.Enqueue(@{ Text = $line.TrimEnd(); Color = 'Gray' })
        }
    }
} catch {
    $HWSync.Queue.Enqueue(@{ Text = ('Runner error: ' + $_.Exception.Message); Color = 'Red' })
} finally {
    $HWSync.Done = $true
}
'@

# <<< HENNYWARE V7 ENGINE <<<
# ==============================================================================

# ==============================================================================
# UI (V7)
# ==============================================================================

[xml]$xaml = @'
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Title="HennyWare v7 - Made by sloppyhenny"
    Width="1280" Height="720"
    MinWidth="960" MinHeight="560"
    WindowStartupLocation="CenterScreen"
    ResizeMode="NoResize"
    WindowStyle="None"
    AllowsTransparency="True"
    Background="Transparent"
    FontFamily="Segoe UI">

    <Window.Resources>
        <SolidColorBrush x:Key="MainBg"     Color="#0B0612"/>
        <SolidColorBrush x:Key="SidebarBg"  Color="#140A20"/>
        <SolidColorBrush x:Key="CardBg"     Color="#1C1030"/>
        <SolidColorBrush x:Key="CardBgAlt"  Color="#150A22"/>
        <SolidColorBrush x:Key="Accent"     Color="#FF4FA3"/>
        <SolidColorBrush x:Key="Cyan"       Color="#5CE1E6"/>
        <SolidColorBrush x:Key="TextMain"   Color="#F6E8FF"/>
        <SolidColorBrush x:Key="TextMuted"  Color="#8A6FA8"/>
        <SolidColorBrush x:Key="ConsoleBg"  Color="#05020A"/>

        <Style x:Key="SideBtn" TargetType="Button">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="{StaticResource TextMain}"/>
            <Setter Property="FontSize" Value="11.5"/>
            <Setter Property="Height" Value="32"/>
            <Setter Property="Margin" Value="0,0,0,3"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="4">
                            <ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Center" Margin="12,0"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#2A1545"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Bd" Property="Opacity" Value="0.4"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="PrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#FF4FA3"/>
            <Setter Property="Foreground" Value="#0B0612"/>
            <Setter Property="FontSize" Value="11.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Height" Value="36"/>
            <Setter Property="Margin" Value="0,0,0,5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="4">
                            <ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Center" Margin="12,0"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#FF74B8"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Bd" Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="TitleBtn" TargetType="Button">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="{StaticResource TextMuted}"/>
            <Setter Property="Width" Value="40"/>
            <Setter Property="Height" Value="36"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#33FF4FA3"/>
                                <Setter Property="Foreground" Value="#FF4FA3"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="MiniBtn" TargetType="Button">
            <Setter Property="Height" Value="24"/>
            <Setter Property="Margin" Value="0,0,6,0"/>
            <Setter Property="Background" Value="#2A1545"/>
            <Setter Property="Foreground" Value="{StaticResource TextMain}"/>
            <Setter Property="BorderBrush" Value="#FF4FA3"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="10"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="4">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="10,0"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#3A1F5C"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="ToolBtn" TargetType="Button">
            <Setter Property="Width" Value="228"/>
            <Setter Property="Height" Value="72"/>
            <Setter Property="Margin" Value="5"/>
            <Setter Property="Background" Value="#150A22"/>
            <Setter Property="Foreground" Value="#F6E8FF"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="#3A2158" BorderThickness="1" CornerRadius="6">
                            <ContentPresenter HorizontalAlignment="Stretch" VerticalAlignment="Center" Margin="10,7"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#FF4FA3"/>
                                <Setter TargetName="Bd" Property="Background" Value="#1E1033"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Opacity" Value="0.8"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Bd" Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Border Background="{StaticResource MainBg}" BorderBrush="#3A1F5C" BorderThickness="1" CornerRadius="8">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="42"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>

            <!-- Title bar -->
            <Border Grid.Row="0" Background="{StaticResource SidebarBg}" CornerRadius="8,8,0,0">
                <Grid Margin="16,0">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                        <TextBlock Text=">(o)__" FontSize="14" FontWeight="Bold" Foreground="{StaticResource Accent}" FontFamily="Consolas"/>
                        <TextBlock Text="  HennyWare v7" FontSize="14" FontWeight="SemiBold" Foreground="{StaticResource TextMain}"/>
                        <TextBlock Text="  -  Made by sloppyhenny" FontSize="11" Foreground="{StaticResource TextMuted}" VerticalAlignment="Center" Margin="4,0,0,0"/>
                    </StackPanel>
                    <StackPanel Grid.Column="1" Orientation="Horizontal">
                        <Button x:Name="MinBtn"   Style="{StaticResource TitleBtn}" Content="_"/>
                        <Button x:Name="CloseBtn" Style="{StaticResource TitleBtn}" Content="X"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- Body -->
            <Grid Grid.Row="1">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="216"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>

                <!-- Sidebar -->
                <Border Grid.Column="0" Background="{StaticResource SidebarBg}" BorderBrush="#3A1F5C" BorderThickness="0,0,1,0">
                    <StackPanel Margin="10,12,10,12">

                        <Border Background="#07030D" CornerRadius="6" Margin="0,0,0,10" Padding="0,10">
                            <TextBlock x:Name="HenBlock" FontFamily="Consolas" FontSize="11"
                                Foreground="{StaticResource Accent}" HorizontalAlignment="Center" TextAlignment="Left"/>
                        </Border>

                        <TextBlock Text="ACTIONS" FontSize="9" FontWeight="Bold" Foreground="{StaticResource TextMuted}" Margin="4,0,0,6"/>
                        <Button x:Name="RunAllBtn"     Content="  Run All + Save Report" Style="{StaticResource PrimaryBtn}"/>
                        <Button x:Name="StopBtn"       Content="  Stop Run"             Style="{StaticResource SideBtn}" IsEnabled="False"/>
                        <Button x:Name="ExportBtn"     Content="  Export Report"        Style="{StaticResource SideBtn}"/>
                        <Button x:Name="LatestBtn"     Content="  Open Latest Report"   Style="{StaticResource SideBtn}"/>
                        <Button x:Name="ClearBtn"      Content="  Clear Results"        Style="{StaticResource SideBtn}"/>
                        <Button x:Name="ReportsBtn"    Content="  Open Reports Folder"  Style="{StaticResource SideBtn}"/>
                        <Button x:Name="OpenRobloxBtn" Content="  Open Roblox Folder"   Style="{StaticResource SideBtn}"/>
                        <Button x:Name="OpenLogsBtn"   Content="  Open Roblox Logs"     Style="{StaticResource SideBtn}"/>
                        <Button x:Name="OpenCmdBtn"    Content="  Open CMD"             Style="{StaticResource SideBtn}"/>

                        <CheckBox x:Name="IncludeSlowChk" Content="Include slow checks in Run All" Foreground="#B9A5D6" FontSize="10" Margin="6,8,0,0"/>

                        <Separator Background="#3A1F5C" Margin="0,10,0,8"/>

                        <TextBlock Text="SEVERITY" FontSize="9" FontWeight="Bold" Foreground="{StaticResource TextMuted}" Margin="4,0,0,4"/>
                        <TextBlock Text="HIGH = strong indicator" FontSize="9.5" Foreground="#FF5470" Margin="4,0,0,1"/>
                        <TextBlock Text="REVIEW = worth a look" FontSize="9.5" Foreground="#F2B84B" Margin="4,0,0,1"/>
                        <TextBlock Text="INFO = information only" FontSize="9.5" Foreground="#5CE1E6" Margin="4,0,0,1"/>
                        <TextBlock Text="OK = nothing flagged" FontSize="9.5" Foreground="#35C58A" Margin="4,0,0,1"/>

                        <Separator Background="#3A1F5C" Margin="0,10,0,8"/>

                        <TextBlock Text="HennyWare v7" FontSize="11" FontWeight="SemiBold" Foreground="{StaticResource TextMain}" Margin="4,0,0,1"/>
                        <TextBlock Text="Made by sloppyhenny" FontSize="10" Foreground="{StaticResource TextMuted}" Margin="4,0,0,4"/>
                        <TextBlock x:Name="AdminBlock" FontSize="10" FontWeight="SemiBold" Margin="4,0,0,4"/>
                        <TextBlock x:Name="InstPathBlock" FontSize="9" Foreground="#5C4380" TextWrapping="Wrap" Margin="4,0"/>
                    </StackPanel>
                </Border>

                <!-- Main panel -->
                <Grid Grid.Column="1" Margin="14,12,14,12">
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="82"/>
                    </Grid.RowDefinitions>

                    <!-- Status -->
                    <Border Grid.Row="0" Background="{StaticResource CardBg}" CornerRadius="6" Padding="16,9">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel>
                                <TextBlock x:Name="StatusTitle" Text="Ready" FontSize="18" FontWeight="SemiBold" Foreground="{StaticResource TextMain}"/>
                                <TextBlock x:Name="StatusSub" Text="Pick a check, or run them all for a saved report." FontSize="10.5" Foreground="{StaticResource TextMuted}"/>
                                <ProgressBar x:Name="RunProgress" Height="4" Margin="0,6,0,0" Minimum="0" Maximum="1" Value="0" Visibility="Collapsed" Foreground="{StaticResource Accent}" Background="#241536" BorderThickness="0"/>
                            </StackPanel>
                            <Border Grid.Column="1" Background="#2A1245" CornerRadius="4" Padding="10,4" VerticalAlignment="Center">
                                <TextBlock x:Name="StatusBadge" Text="IDLE" FontSize="12" FontWeight="Bold" Foreground="{StaticResource Cyan}"/>
                            </Border>
                        </Grid>
                    </Border>

                    <!-- Severity summary -->
                    <Border Grid.Row="1" Background="{StaticResource CardBg}" CornerRadius="6" Padding="12,6" Margin="0,8,0,0">
                        <Grid>
                            <StackPanel x:Name="SummaryPanel" Orientation="Horizontal" VerticalAlignment="Center"/>
                            <TextBlock x:Name="RunCount" HorizontalAlignment="Right" VerticalAlignment="Center" FontSize="10" Foreground="{StaticResource TextMuted}" Text="0 / 0 checks run"/>
                        </Grid>
                    </Border>

                    <!-- Checks + results -->
                    <Grid Grid.Row="2" Margin="0,8,0,0">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="10"/>
                            <ColumnDefinition Width="500"/>
                        </Grid.ColumnDefinitions>

                        <Border Grid.Column="0" Background="{StaticResource CardBg}" CornerRadius="6">
                            <TabControl x:Name="ToolsTab" Background="Transparent" BorderThickness="0" Padding="0">
                                <TabControl.Resources>
                                    <Style TargetType="TabItem">
                                        <Setter Property="Foreground" Value="{StaticResource TextMuted}"/>
                                        <Setter Property="FontSize" Value="10.5"/>
                                        <Setter Property="Cursor" Value="Hand"/>
                                        <Setter Property="Template">
                                            <Setter.Value>
                                                <ControlTemplate TargetType="TabItem">
                                                    <Border x:Name="TabBorder" Background="Transparent" CornerRadius="4" Margin="2,4,2,0" Padding="8,5">
                                                        <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                                    </Border>
                                                    <ControlTemplate.Triggers>
                                                        <Trigger Property="IsSelected" Value="True">
                                                            <Setter TargetName="TabBorder" Property="Background" Value="{StaticResource Accent}"/>
                                                            <Setter Property="Foreground" Value="#0B0612"/>
                                                        </Trigger>
                                                        <MultiTrigger>
                                                            <MultiTrigger.Conditions>
                                                                <Condition Property="IsMouseOver" Value="True"/>
                                                                <Condition Property="IsSelected" Value="False"/>
                                                            </MultiTrigger.Conditions>
                                                            <Setter TargetName="TabBorder" Property="Background" Value="#2A1545"/>
                                                            <Setter Property="Foreground" Value="{StaticResource TextMain}"/>
                                                        </MultiTrigger>
                                                    </ControlTemplate.Triggers>
                                                </ControlTemplate>
                                            </Setter.Value>
                                        </Setter>
                                    </Style>
                                </TabControl.Resources>
                            </TabControl>
                        </Border>

                        <Border Grid.Column="2" Background="{StaticResource CardBg}" CornerRadius="6">
                            <Grid>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="Auto"/>
                                    <RowDefinition Height="*"/>
                                </Grid.RowDefinitions>
                                <Border Grid.Row="0" Background="{StaticResource CardBgAlt}" CornerRadius="6,6,0,0" Padding="12,9">
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <StackPanel>
                                            <TextBlock x:Name="ResultTitle" Text="Results" FontSize="13.5" FontWeight="SemiBold" Foreground="{StaticResource TextMain}" TextTrimming="CharacterEllipsis"/>
                                            <TextBlock x:Name="ResultMeta" Text="Pick a check to see its results in the app." FontSize="9.5" Foreground="{StaticResource TextMuted}" Margin="0,2,0,0" TextTrimming="CharacterEllipsis"/>
                                        </StackPanel>
                                        <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                                            <Button x:Name="ResultRerunBtn" Content="Re-run" Style="{StaticResource MiniBtn}" Visibility="Collapsed"/>
                                            <Border x:Name="ResultBadgeBorder" Background="#241536" CornerRadius="4" Padding="8,3" VerticalAlignment="Center">
                                                <TextBlock x:Name="ResultBadge" Text="IDLE" FontSize="10" FontWeight="Bold" Foreground="{StaticResource TextMuted}"/>
                                            </Border>
                                        </StackPanel>
                                    </Grid>
                                </Border>
                                <RichTextBox x:Name="ResultBox" Grid.Row="1" Background="Transparent" Foreground="{StaticResource TextMain}"
                                    BorderThickness="0" FontFamily="Consolas" FontSize="11" IsReadOnly="True"
                                    VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                                    Padding="12,8" IsDocumentEnabled="False"/>
                            </Grid>
                        </Border>
                    </Grid>

                    <!-- Activity console -->
                    <Border Grid.Row="3" Background="{StaticResource ConsoleBg}" CornerRadius="6" Padding="12,7" Margin="0,8,0,0">
                        <Grid>
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>
                            <TextBlock Text="ACTIVITY CONSOLE" FontSize="9" FontWeight="Bold" Foreground="#5C4380" FontFamily="Consolas" Margin="0,0,0,3"/>
                            <TextBox x:Name="LogBox" Grid.Row="1" Background="Transparent" Foreground="{StaticResource Cyan}"
                                BorderThickness="0" FontFamily="Consolas" FontSize="10.5" IsReadOnly="True"
                                VerticalScrollBarVisibility="Auto" TextWrapping="Wrap"/>
                        </Grid>
                    </Border>
                </Grid>
            </Grid>
        </Grid>
    </Border>
</Window>
'@


# ==============================================================================
# DISCLAIMER
# ==============================================================================

[xml]$disclaimerXaml = @'
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Title="HennyWare v7"
    Width="600" Height="700"
    WindowStartupLocation="CenterScreen"
    ResizeMode="NoResize"
    WindowStyle="None"
    AllowsTransparency="True"
    Background="Transparent"
    FontFamily="Segoe UI">
    <Border Background="#0B0612" BorderBrush="#3A1F5C" BorderThickness="1" CornerRadius="8" Padding="24">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="*"/>
                <RowDefinition Height="56"/>
            </Grid.RowDefinitions>
            <StackPanel Grid.Row="0">
                <TextBlock Text="HennyWare v7" FontSize="20" FontWeight="Bold" Foreground="#FF4FA3" Margin="0,0,0,12"/>
                <TextBlock TextWrapping="Wrap" Foreground="#F6E8FF" FontSize="12.5" Margin="0,0,0,10"
                           Text="HennyWare v7 runs local diagnostic checks. Nothing is uploaded or downloaded. Most checks only read Windows records; the Amcache check creates a temporary snapshot in TEMP and removes it after reading. Results now open inside the app instead of separate windows."/>
                <TextBlock TextWrapping="Wrap" Foreground="#F6E8FF" FontSize="12.5" Margin="0,0,0,10"
                           Text="Some checks inspect browser history keywords, PowerShell command history, device identifiers, network details, recent files, installed apps and Windows execution records. Hardware identifiers are shown as short SHA-256 fingerprints rather than raw serials."/>
                <TextBlock TextWrapping="Wrap" Foreground="#F6E8FF" FontSize="12.5" Margin="0,0,0,10"
                           Text="Each check gets a severity label based on what it finds: HIGH = strong indicator, REVIEW = worth a look, INFO = information only, OK = nothing flagged. Flagged results are leads for manual review, not proof of cheating."/>
                <TextBlock TextWrapping="Wrap" Foreground="#F6E8FF" FontSize="12.5" Margin="0,0,0,10"
                           Text="Only run checks with the computer owner's informed permission. Reports are saved locally to the Desktop and can contain private activity and device details. Review them before sharing."/>
                <TextBlock TextWrapping="Wrap" Foreground="#F6E8FF" FontSize="12.5" FontWeight="SemiBold"
                           Text="To continue, you must agree with everything stated above."/>
            </StackPanel>
            <Grid Grid.Row="1" VerticalAlignment="Bottom">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="12"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <Button x:Name="CancelBtn" Grid.Column="0" Content="Cancel" Height="40"
                        Background="Transparent" Foreground="#F6E8FF" BorderBrush="#3A1F5C" BorderThickness="1"
                        Cursor="Hand" FontSize="13"/>
                <Button x:Name="AcceptBtn" Grid.Column="2" Content="Accept &amp; Continue" Height="40"
                        Background="#1C1030" Foreground="#FF4FA3" BorderBrush="#FF4FA3" BorderThickness="1"
                        Cursor="Hand" FontSize="13" FontWeight="SemiBold"/>
            </Grid>
        </Grid>
    </Border>
</Window>
'@

$disclaimerWindow = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $disclaimerXaml))
$workArea = [System.Windows.SystemParameters]::WorkArea
if ($disclaimerWindow.Width -gt $workArea.Width) { $disclaimerWindow.Width = $workArea.Width }
if ($disclaimerWindow.Height -gt $workArea.Height) { $disclaimerWindow.Height = $workArea.Height }
$disclaimerWindow.Add_MouseLeftButtonDown({ try { $disclaimerWindow.DragMove() } catch {} })
$script:disclaimerAccepted = $false
$disclaimerWindow.FindName("AcceptBtn").Add_Click({ $script:disclaimerAccepted = $true; $disclaimerWindow.Close() })
$disclaimerWindow.FindName("CancelBtn").Add_Click({ $disclaimerWindow.Close() })
$disclaimerWindow.ShowDialog() | Out-Null
if (-not $script:disclaimerAccepted) { return }


# ==============================================================================
# SPLASH: red dripping HENNYWAREV7 (shows before the tools window)
# ==============================================================================

function Show-Splash {
    $bc = New-Object System.Windows.Media.BrushConverter
    $red = $bc.ConvertFrom("#E01414")
    $rand = New-Object System.Random

    $win = New-Object System.Windows.Window
    $win.WindowStyle = "None"
    $win.AllowsTransparency = $true
    $win.Background = [System.Windows.Media.Brushes]::Transparent
    $win.Width = 720
    $win.Height = 360
    $win.ResizeMode = "NoResize"
    $win.WindowStartupLocation = "CenterScreen"
    $win.Topmost = $true
    $win.ShowInTaskbar = $false
    $script:splashWin = $win

    $border = New-Object System.Windows.Controls.Border
    $border.Background = $bc.ConvertFrom("#0B0612")
    $border.BorderBrush = $bc.ConvertFrom("#3A1F5C")
    $border.BorderThickness = 1
    $border.CornerRadius = 8

    $grid = New-Object System.Windows.Controls.Grid
    $r0 = New-Object System.Windows.Controls.RowDefinition
    $r1 = New-Object System.Windows.Controls.RowDefinition
    $r1.Height = [System.Windows.GridLength]::Auto
    [void]$grid.RowDefinitions.Add($r0)
    [void]$grid.RowDefinitions.Add($r1)

    $word = "HENNYWAREV7"
    $letterW = 58
    $canvas = New-Object System.Windows.Controls.Canvas
    $canvas.Width = $letterW * $word.Length
    $canvas.Height = 260
    $canvas.HorizontalAlignment = "Center"
    $canvas.VerticalAlignment = "Top"
    $canvas.Margin = "0,40,0,0"

    $dur = { param($sec) New-Object System.Windows.Duration -ArgumentList ([TimeSpan]::FromSeconds($sec)) }

    for ($i = 0; $i -lt $word.Length; $i++) {
        $x = $i * $letterW
        $dripCount = $rand.Next(1, 3)
        for ($d = 0; $d -lt $dripCount; $d++) {
            $offset = if ($d -eq 0) { $rand.Next(-14, -2) } else { $rand.Next(6, 16) }
            $dx    = $x + ($letterW / 2) + $offset - 5
            $len   = $rand.Next(40, 150)
            $secs  = $rand.Next(15, 30) / 10.0
            $begin = [TimeSpan]::FromSeconds($rand.Next(0, 1400) / 1000.0)
            $forever = [System.Windows.Media.Animation.RepeatBehavior]::Forever

            $group = New-Object System.Windows.Controls.Canvas
            $group.Width = 10
            $group.Height = 250
            $group.Opacity = 0
            [System.Windows.Controls.Canvas]::SetLeft($group, $dx)
            [System.Windows.Controls.Canvas]::SetTop($group, 0)

            $rect = New-Object System.Windows.Shapes.Rectangle
            $rect.Width = 6
            $rect.Height = 0
            $rect.RadiusX = 3
            $rect.RadiusY = 3
            $rect.Fill = $red
            [System.Windows.Controls.Canvas]::SetLeft($rect, 2)
            [System.Windows.Controls.Canvas]::SetTop($rect, 58)

            $drop = New-Object System.Windows.Shapes.Ellipse
            $drop.Width = 10
            $drop.Height = 13
            $drop.Fill = $red
            [System.Windows.Controls.Canvas]::SetLeft($drop, 0)
            [System.Windows.Controls.Canvas]::SetTop($drop, 52)

            [void]$group.Children.Add($rect)
            [void]$group.Children.Add($drop)
            [void]$canvas.Children.Add($group)

            $ha = New-Object System.Windows.Media.Animation.DoubleAnimation
            $ha.From = 0; $ha.To = $len
            $ha.Duration = & $dur $secs
            $ha.BeginTime = $begin
            $ha.RepeatBehavior = $forever
            $ha.AccelerationRatio = 0.5
            $rect.BeginAnimation([System.Windows.Shapes.Rectangle]::HeightProperty, $ha)

            $ta = New-Object System.Windows.Media.Animation.DoubleAnimation
            $ta.From = 52; $ta.To = (58 + $len - 6)
            $ta.Duration = & $dur $secs
            $ta.BeginTime = $begin
            $ta.RepeatBehavior = $forever
            $ta.AccelerationRatio = 0.5
            $drop.BeginAnimation([System.Windows.Controls.Canvas]::TopProperty, $ta)

            $oa = New-Object System.Windows.Media.Animation.DoubleAnimationUsingKeyFrames
            $oa.Duration = & $dur $secs
            $oa.BeginTime = $begin
            $oa.RepeatBehavior = $forever
            [void]$oa.KeyFrames.Add((New-Object System.Windows.Media.Animation.LinearDoubleKeyFrame -ArgumentList 1.0, ([System.Windows.Media.Animation.KeyTime]::FromPercent(0.0))))
            [void]$oa.KeyFrames.Add((New-Object System.Windows.Media.Animation.LinearDoubleKeyFrame -ArgumentList 1.0, ([System.Windows.Media.Animation.KeyTime]::FromPercent(0.75))))
            [void]$oa.KeyFrames.Add((New-Object System.Windows.Media.Animation.LinearDoubleKeyFrame -ArgumentList 0.0, ([System.Windows.Media.Animation.KeyTime]::FromPercent(1.0))))
            $group.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $oa)
        }
    }

    for ($i = 0; $i -lt $word.Length; $i++) {
        $tb = New-Object System.Windows.Controls.TextBlock
        $tb.Text = [string]$word[$i]
        $tb.FontFamily = New-Object System.Windows.Media.FontFamily("Impact, Arial Black, Segoe UI")
        $tb.FontSize = 70
        $tb.Foreground = $red
        $tb.Width = $letterW
        $tb.TextAlignment = "Center"
        [System.Windows.Controls.Canvas]::SetLeft($tb, $i * $letterW)
        [System.Windows.Controls.Canvas]::SetTop($tb, 0)
        [void]$canvas.Children.Add($tb)
    }

    $sub = New-Object System.Windows.Controls.TextBlock
    $sub.Text = "made by sloppyhenny"
    $sub.FontSize = 12
    $sub.Foreground = $bc.ConvertFrom("#8A6FA8")
    $sub.HorizontalAlignment = "Center"
    $sub.Margin = "0,0,0,14"
    [System.Windows.Controls.Grid]::SetRow($sub, 1)

    [void]$grid.Children.Add($canvas)
    [void]$grid.Children.Add($sub)
    $border.Child = $grid
    $win.Content = $border

    $fade = New-Object System.Windows.Media.Animation.DoubleAnimation
    $fade.From = 0; $fade.To = 1
    $fade.Duration = & $dur 0.5
    $win.BeginAnimation([System.Windows.Window]::OpacityProperty, $fade)

    $win.Add_MouseLeftButtonDown({ $script:splashWin.Close() })
    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromSeconds(3.2)
    $timer.Add_Tick({ $this.Stop(); $script:splashWin.Close() })
    $timer.Start()

    $win.ShowDialog() | Out-Null
}

Show-Splash


# ==============================================================================
# LOAD MAIN WINDOW + HELPERS
# ==============================================================================

$window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
if ($window.Width -gt $workArea.Width) { $window.Width = $workArea.Width }
if ($window.Height -gt $workArea.Height) { $window.Height = $workArea.Height }

$MinBtn           = $window.FindName("MinBtn")
$CloseBtn         = $window.FindName("CloseBtn")
$StatusTitle      = $window.FindName("StatusTitle")
$StatusSub        = $window.FindName("StatusSub")
$StatusBadge      = $window.FindName("StatusBadge")
$RunProgress      = $window.FindName("RunProgress")
$SummaryPanel     = $window.FindName("SummaryPanel")
$RunCount         = $window.FindName("RunCount")
$ToolsTab         = $window.FindName("ToolsTab")
$LogBox           = $window.FindName("LogBox")
$RunAllBtn        = $window.FindName("RunAllBtn")
$StopBtn          = $window.FindName("StopBtn")
$ExportBtn        = $window.FindName("ExportBtn")
$LatestBtn        = $window.FindName("LatestBtn")
$ClearBtn         = $window.FindName("ClearBtn")
$ReportsBtn       = $window.FindName("ReportsBtn")
$OpenRobloxBtn    = $window.FindName("OpenRobloxBtn")
$OpenLogsBtn      = $window.FindName("OpenLogsBtn")
$OpenCmdBtn       = $window.FindName("OpenCmdBtn")
$IncludeSlowChk   = $window.FindName("IncludeSlowChk")
$HenBlock         = $window.FindName("HenBlock")
$AdminBlock       = $window.FindName("AdminBlock")
$InstPathBlock    = $window.FindName("InstPathBlock")
$ResultTitle      = $window.FindName("ResultTitle")
$ResultMeta       = $window.FindName("ResultMeta")
$ResultBadge      = $window.FindName("ResultBadge")
$ResultBadgeBorder = $window.FindName("ResultBadgeBorder")
$ResultRerunBtn   = $window.FindName("ResultRerunBtn")
$ResultBox        = $window.FindName("ResultBox")

$ResultBox.Document.PagePadding = [System.Windows.Thickness]::new(0, 0, 0, 0)

$script:BrushCache = @{}
function Get-Brush {
    param([string]$Hex)
    if (-not $script:BrushCache.ContainsKey($Hex)) {
        $script:BrushCache[$Hex] = [System.Windows.Media.BrushConverter]::new().ConvertFrom($Hex)
    }
    return $script:BrushCache[$Hex]
}

$reportDir = Join-Path ([Environment]::GetFolderPath("Desktop")) "HennyWare Reports"
$InstPathBlock.Text = "Reports save to:`n$reportDir"
if ($isAdmin) {
    $AdminBlock.Text = "Admin: YES"
    $AdminBlock.Foreground = Get-Brush "#5CE1E6"
} else {
    $AdminBlock.Text = "Admin: NO (some checks need it)"
    $AdminBlock.Foreground = Get-Brush "#FF4FA3"
}

function Write-Log {
    param([string]$msg)
    $time = Get-Date -Format "HH:mm:ss"
    $LogBox.Dispatcher.Invoke([Action]{
        $LogBox.AppendText("[$time] $msg`r`n")
        $LogBox.ScrollToEnd()
    })
}

function Set-Status {
    param([string]$title, [string]$sub, [string]$badge = "IDLE", [string]$badgeColor = "#5CE1E6")
    $brush = Get-Brush $badgeColor
    $window.Dispatcher.Invoke([Action]{
        $StatusTitle.Text = $title
        $StatusSub.Text   = $sub
        $StatusBadge.Text = $badge
        $StatusBadge.Foreground = $brush
    })
}

function Clear-ResultDocument {
    $ResultBox.Document.Blocks.Clear()
}

function Add-ResultLine {
    param([string]$Text, [string]$ColorName)
    $hex = $script:ConsoleHex[$ColorName]
    if (-not $hex) { $hex = '#D6C7E6' }
    $p = New-Object System.Windows.Documents.Paragraph
    $p.Margin = [System.Windows.Thickness]::new(0, 0, 0, 0)
    $r = New-Object System.Windows.Documents.Run($Text)
    $r.Foreground = Get-Brush $hex
    [void]$p.Inlines.Add($r)
    [void]$ResultBox.Document.Blocks.Add($p)
    $ResultBox.ScrollToEnd()
}

function Set-Badge {
    param([string]$Key)
    $sev = $script:Severity[$Key]
    $ResultBadge.Text = $sev.Label
    $ResultBadge.Foreground = Get-Brush $sev.Color
    $ResultBadgeBorder.Background = Get-Brush $sev.Soft
}

function Set-CheckDot {
    param($Tool, [string]$Key)
    $ui = $script:CheckUi[$Tool.Name]
    if (-not $ui) { return }
    $sev = $script:Severity[$Key]
    $ui.Dot.Fill = Get-Brush $sev.Color
    $ui.Dot.ToolTip = $sev.Help
}

function Update-Summary {
    $counts = @{ High = 0; Review = 0; Info = 0; OK = 0 }
    foreach ($r in $script:results.Values) {
        if ($counts.ContainsKey($r.Severity)) { $counts[$r.Severity]++ }
    }
    foreach ($k in 'High', 'Review', 'Info', 'OK') { $script:SumLabels[$k].Text = [string]$counts[$k] }
    $RunCount.Text = ("{0} / {1} checks run" -f $script:results.Count, @($ToolData).Count)
}

function Update-ResultHeader {
    param($Res)
    $ResultTitle.Text = $Res.Name
    $ResultMeta.Text = ("{0}  |  {1}s  |  {2} lines" -f $Res.Category, $Res.Duration, $Res.Lines.Count)
    Set-Badge $Res.Severity
    $ResultRerunBtn.Visibility = "Visible"
    $tool = $ToolData | Where-Object { $_.Name -eq $Res.Name } | Select-Object -First 1
    $ResultRerunBtn.Tag = $tool
}

function Reset-ResultPanelIdle {
    Clear-ResultDocument
    $ResultTitle.Text = "Results"
    $ResultMeta.Text = "Pick a check to see its results in the app."
    Set-Badge "NotRun"
    $ResultBadge.Text = "IDLE"
    $ResultRerunBtn.Visibility = "Collapsed"
    $ResultRerunBtn.Tag = $null
}

function Show-ResultFor {
    param([string]$Name)
    $tool = $ToolData | Where-Object { $_.Name -eq $Name } | Select-Object -First 1
    if (-not $tool) { return }
    Clear-ResultDocument
    if ($script:active -and $script:active.Tool.Name -eq $Name) {
        $run = $script:active
        $run.Rendered = 0
        $ResultTitle.Text = $tool.Name
        $ResultMeta.Text = ("{0}  |  running..." -f $tool.Category)
        Set-Badge "Running"
        $ResultRerunBtn.Visibility = "Collapsed"
        if ($run.Lines.Count -eq 0) {
            Add-ResultLine "Running check..." "DarkGray"
        } else {
            foreach ($l in $run.Lines) { Add-ResultLine $l.Text $l.Color }
            $run.Rendered = $run.Lines.Count
        }
        return
    }
    if ($script:results.ContainsKey($Name)) {
        $res = $script:results[$Name]
        foreach ($l in $res.Lines) { Add-ResultLine $l.Text $l.Color }
        Update-ResultHeader $res
        return
    }
    $ResultTitle.Text = $tool.Name
    $ResultMeta.Text = ("{0}  |  not run yet" -f $tool.Category)
    Set-Badge "NotRun"
    $ResultRerunBtn.Visibility = "Collapsed"
    Add-ResultLine "This check has not run yet." "DarkGray"
    Add-ResultLine "Click its button to run it, or press Run All + Save Report." "DarkGray"
}


# ==============================================================================
# CHECK RUNNER (runspaces, live output)
# ==============================================================================

$script:queue = New-Object System.Collections.Queue
$script:active = $null
$script:selectedName = $null
$script:runningAll = $false
$script:cancelRequested = $false
$script:runTotal = 0
$script:runDone = 0
$script:lastSavedHtml = $null
$script:lastSavedTxt = $null

function Start-Run {
    param($Tool)
    $sync = [hashtable]::Synchronized(@{
        Queue = (New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]')
        Done  = $false
    })
    $rs = $null
    $ps = $null
    try {
        $rs = [runspacefactory]::CreateRunspace()
        $rs.ApartmentState = [System.Threading.ApartmentState]::STA
        $rs.Open()
        $rs.SessionStateProxy.SetVariable('HWSync', $sync)
        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        [void]$ps.AddScript($script:RunnerWrapper).AddArgument([string]$Tool.Command)
        $handle = $ps.BeginInvoke()
    } catch {
        Write-Log "Could not start check: $($Tool.Name) - $($_.Exception.Message)"
        try { if ($ps) { $ps.Dispose() } } catch { }
        try { if ($rs) { $rs.Close(); $rs.Dispose() } } catch { }
        $Tool.Status = "Not run"
        Set-CheckDot $Tool "NotRun"
        Set-Status "Ready" "The check could not start. See the activity console." "IDLE" "#F2B84B"
        if ($script:runningAll) {
            $script:runDone++
            if ($script:cancelRequested) {
                $script:queue.Clear()
                Finish-RunAll $true
            } else {
                Start-NextQueued
            }
        }
        return
    }

    if ($script:results.ContainsKey($Tool.Name)) {
        $script:results.Remove($Tool.Name)
        Update-Summary
    }
    $run = @{
        Tool = $Tool; Sync = $sync; PS = $ps; RS = $rs; Handle = $handle
        Started = Get-Date; Lines = (New-Object System.Collections.ArrayList)
        High = 0; Review = 0; Info = 0; OK = 0; Rendered = 0
    }
    $script:active = $run
    $script:selectedName = $Tool.Name
    $Tool.Status = "Running"
    Set-CheckDot $Tool "Running"
    Show-ResultFor $Tool.Name
    Set-Status "Running: $($Tool.Name)" $Tool.Desc "RUNNING" "#FF4FA3"
    Write-Log "Running check: $($Tool.Name)"
}

function Update-ActiveRun {
    if (-not $script:active) { return }
    $run = $script:active
    $item = $null
    while ($run.Sync.Queue.TryDequeue([ref]$item)) {
        if ($null -eq $item) { continue }
        $sev = Get-LineSeverity $item.Text $item.Color
        [void]$run.Lines.Add(@{ Text = $item.Text; Color = $item.Color; Severity = $sev })
        switch ($sev) {
            'High'   { $run.High++ }
            'Review' { $run.Review++ }
            'OK'     { $run.OK++ }
            default  { $run.Info++ }
        }
        if ($script:selectedName -eq $run.Tool.Name) {
            if ($run.Rendered -eq 0) { Clear-ResultDocument }
            Add-ResultLine $item.Text $item.Color
            $run.Rendered++
        }
    }
    if ($run.Sync.Done) { Complete-ActiveRun }
}

function Complete-ActiveRun {
    $run = $script:active
    try { [void]$run.PS.EndInvoke($run.Handle) } catch { }
    try { $run.PS.Dispose() } catch { }
    try { $run.RS.Close(); $run.RS.Dispose() } catch { }

    $tool = $run.Tool
    $dur = [math]::Round(((Get-Date) - $run.Started).TotalSeconds, 1)
    $sev = Get-RunSeverity $run
    $res = @{
        Name = $tool.Name; Desc = $tool.Desc; Category = $tool.Category
        Severity = $sev; Duration = $dur; When = (Get-Date)
        Lines = $run.Lines
        High = $run.High; Review = $run.Review; Info = $run.Info; OK = $run.OK
    }
    $script:results[$tool.Name] = $res
    $tool.Status = $sev
    Set-CheckDot $tool $sev
    if ($script:selectedName -eq $tool.Name) { Update-ResultHeader $res }
    Update-Summary
    Write-Log ("Finished: {0}  [{1}]  {2}s" -f $tool.Name, $script:Severity[$sev].Label, $dur)

    $finishedName = $tool.Name
    $script:active = $null

    if ($script:runningAll) {
        $script:runDone++
        if ($RunProgress.Maximum -gt 0) { $RunProgress.Value = [Math]::Min($script:runDone, $RunProgress.Maximum) }
    }
    if ($script:cancelRequested) {
        $script:queue.Clear()
        Finish-RunAll $true
        return
    }
    if ($script:runningAll -and $script:queue.Count -gt 0) {
        $nxt = $script:queue.Peek()
        Set-Status ("Run All: {0} of {1} finished" -f $script:runDone, $script:runTotal) ("Last: {0}  |  Next: {1}" -f $finishedName, $nxt.Name) "RUNNING" "#FF4FA3"
    }
    Start-NextQueued
}

function Start-NextQueued {
    if ($script:queue.Count -gt 0) {
        $next = $script:queue.Dequeue()
        Start-Run $next
        return
    }
    if ($script:runningAll) { Finish-RunAll $false }
}

function Finish-RunAll {
    param([bool]$Cancelled = $false)
    $script:runningAll = $false
    $script:cancelRequested = $false
    $RunProgress.Visibility = "Collapsed"
    $StopBtn.IsEnabled = $false
    if ($Cancelled) {
        Set-Status "Run stopped" ("Run All stopped after {0} of {1} checks. Partial results stay on screen." -f $script:runDone, $script:runTotal) "STOPPED" "#F2B84B"
        Write-Log ("Run All stopped. {0} of {1} checks finished." -f $script:runDone, $script:runTotal)
        Update-Summary
        return
    }
    $base = Save-Report
    if ($base) {
        Set-Status "Run All complete" "HTML and TXT reports saved to the HennyWare Reports folder." "DONE" "#35C58A"
        Write-Log ("Run All complete. HTML: {0}.html" -f $base)
        Write-Log ("Run All complete. TXT : {0}.txt" -f $base)
    } else {
        Set-Status "Run All complete" "Results finished, but the report did not save. Check the activity console." "DONE" "#F2B84B"
    }
    Update-Summary
}

function Save-Report {
    $ordered = @(Get-OrderedResults)
    if ($ordered.Count -eq 0) { Write-Log "No results to save yet."; return $null }
    try {
        if (-not (Test-Path -LiteralPath $reportDir)) { New-Item -ItemType Directory -Path $reportDir -Force | Out-Null }
        $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $base = Join-Path $reportDir "HennyWare_V7_$stamp"
        $htmlPath = "$base.html"
        $txtPath = "$base.txt"
        Set-Content -LiteralPath $htmlPath -Value (New-ReportHtml) -Encoding UTF8 -Force
        Set-Content -LiteralPath $txtPath -Value (New-ReportText) -Encoding UTF8 -Force
        $script:lastSavedHtml = $htmlPath
        $script:lastSavedTxt = $txtPath
        return $base
    } catch {
        Write-Log "Could not save report: $($_.Exception.Message)"
        return $null
    }
}

function Select-CheckFromClick {
    param($Tool)
    if ($script:active -and $script:active.Tool.Name -eq $Tool.Name) {
        $script:selectedName = $Tool.Name
        Show-ResultFor $Tool.Name
        return
    }
    if ($script:results.ContainsKey($Tool.Name)) {
        $script:selectedName = $Tool.Name
        Show-ResultFor $Tool.Name
        return
    }
    if ($script:active) {
        if (-not $script:queue.Contains($Tool)) {
            $script:queue.Enqueue($Tool)
            Write-Log "Queued check: $($Tool.Name)"
            Set-Status "Running: $($script:active.Tool.Name)" "Queued next: $($Tool.Name)" "BUSY" "#5CE1E6"
        }
        $script:selectedName = $Tool.Name
        Show-ResultFor $Tool.Name
        return
    }
    Start-Run $Tool
}


# ==============================================================================
# SUMMARY PILLS + TABS + CHECK BUTTONS
# ==============================================================================

$script:SumLabels = @{}
foreach ($key in 'High', 'Review', 'Info', 'OK') {
    $sev = $script:Severity[$key]
    $pill = New-Object System.Windows.Controls.Border
    $pill.CornerRadius = [System.Windows.CornerRadius]::new(10)
    $pill.Background = Get-Brush $sev.Soft
    $pill.Padding = [System.Windows.Thickness]::new(10, 4, 10, 4)
    $pill.Margin = [System.Windows.Thickness]::new(0, 0, 7, 0)
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Orientation = "Horizontal"
    $dot = New-Object System.Windows.Shapes.Ellipse
    $dot.Width = 7; $dot.Height = 7
    $dot.Fill = Get-Brush $sev.Color
    $dot.VerticalAlignment = "Center"
    $dot.Margin = [System.Windows.Thickness]::new(0, 0, 6, 0)
    $lbl = New-Object System.Windows.Controls.TextBlock
    $lbl.Text = $sev.Label
    $lbl.FontSize = 9
    $lbl.FontWeight = "Bold"
    $lbl.Foreground = Get-Brush $sev.Color
    $lbl.VerticalAlignment = "Center"
    $cnt = New-Object System.Windows.Controls.TextBlock
    $cnt.Text = "0"
    $cnt.FontSize = 12
    $cnt.FontWeight = "Bold"
    $cnt.Foreground = Get-Brush $sev.Color
    $cnt.Margin = [System.Windows.Thickness]::new(6, 0, 0, 0)
    $cnt.VerticalAlignment = "Center"
    [void]$sp.Children.Add($dot)
    [void]$sp.Children.Add($lbl)
    [void]$sp.Children.Add($cnt)
    $pill.Child = $sp
    [void]$SummaryPanel.Children.Add($pill)
    $script:SumLabels[$key] = $cnt
}

$Categories = @(
    @{ Key = "Roblox"; Label = "Roblox" },
    @{ Key = "Execution"; Label = "Execution" },
    @{ Key = "Files"; Label = "Files" },
    @{ Key = "System"; Label = "System" },
    @{ Key = "Network"; Label = "Network" },
    @{ Key = "Persistence"; Label = "Persistence" },
    @{ Key = "Account Review"; Label = "Accounts" }
)
$toolStyle = $window.FindResource("ToolBtn")
$script:CheckUi = @{}

foreach ($cat in $Categories) {
    $tab = New-Object System.Windows.Controls.TabItem
    $tab.Header = $cat.Label

    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = "Auto"
    $scroll.HorizontalScrollBarVisibility = "Disabled"

    $wrap = New-Object System.Windows.Controls.WrapPanel
    $wrap.Margin = "6"

    foreach ($tool in ($ToolData | Where-Object { $_.Category -eq $cat.Key })) {
        $btn = New-Object System.Windows.Controls.Button
        $btn.Style = $toolStyle
        $btn.Tag = $tool
        $tool.Status = "Not run"

        $content = New-Object System.Windows.Controls.Grid
        $r0 = New-Object System.Windows.Controls.RowDefinition
        $r0.Height = [System.Windows.GridLength]::Auto
        $r1 = New-Object System.Windows.Controls.RowDefinition
        $r1.Height = [System.Windows.GridLength]::Auto
        [void]$content.RowDefinitions.Add($r0)
        [void]$content.RowDefinitions.Add($r1)
        $c0 = New-Object System.Windows.Controls.ColumnDefinition
        $c1 = New-Object System.Windows.Controls.ColumnDefinition
        $c1.Width = [System.Windows.GridLength]::Auto
        [void]$content.ColumnDefinitions.Add($c0)
        [void]$content.ColumnDefinitions.Add($c1)

        $nameBlock = New-Object System.Windows.Controls.TextBlock
        $nameBlock.Text = $tool.Name
        $nameBlock.FontSize = 11.5
        $nameBlock.FontWeight = "SemiBold"
        $nameBlock.TextTrimming = "CharacterEllipsis"
        $nameBlock.VerticalAlignment = "Center"

        $right = New-Object System.Windows.Controls.StackPanel
        $right.Orientation = "Horizontal"
        $right.VerticalAlignment = "Center"
        $right.Margin = [System.Windows.Thickness]::new(6, 0, 0, 0)
        if ($tool.Slow) {
            $slow = New-Object System.Windows.Controls.TextBlock
            $slow.Text = "SLOW"
            $slow.FontSize = 8
            $slow.FontWeight = "Bold"
            $slow.Foreground = Get-Brush "#F2B84B"
            $slow.VerticalAlignment = "Center"
            $slow.Margin = [System.Windows.Thickness]::new(0, 0, 5, 0)
            [void]$right.Children.Add($slow)
        }
        $dot = New-Object System.Windows.Shapes.Ellipse
        $dot.Width = 10; $dot.Height = 10
        $dot.Fill = Get-Brush $script:Severity["NotRun"].Color
        $dot.ToolTip = $script:Severity["NotRun"].Help
        $dot.VerticalAlignment = "Center"
        [void]$right.Children.Add($dot)

        [System.Windows.Controls.Grid]::SetColumn($right, 1)
        [void]$content.Children.Add($nameBlock)
        [void]$content.Children.Add($right)

        $descBlock = New-Object System.Windows.Controls.TextBlock
        $descBlock.Text = $tool.Desc
        $descBlock.FontSize = 9
        $descBlock.Opacity = 0.7
        $descBlock.TextWrapping = "Wrap"
        $descBlock.TextTrimming = "CharacterEllipsis"
        $descBlock.MaxHeight = 26
        $descBlock.Margin = [System.Windows.Thickness]::new(0, 3, 0, 0)
        [System.Windows.Controls.Grid]::SetRow($descBlock, 1)
        [System.Windows.Controls.Grid]::SetColumnSpan($descBlock, 2)
        [void]$content.Children.Add($descBlock)

        $btn.Content = $content
        $btn.Add_Click({
            param($sender, $e)
            Select-CheckFromClick $sender.Tag
        })

        $script:CheckUi[$tool.Name] = @{ Dot = $dot; Btn = $btn; Tool = $tool }
        [void]$wrap.Children.Add($btn)
    }

    $scroll.Content = $wrap
    $tab.Content = $scroll
    [void]$ToolsTab.Items.Add($tab)
}


# ==============================================================================
# HEN ANIMATION
# ==============================================================================

function New-HenFrame { param($eye, $feet) return (@('   __      ', " >($eye )___  ", '  (  ._> /  ', $feet) -join "`n") }
$feetA = '   `---''   '
$feetB = '   /| |\    '
$henFrames = @(
    (New-HenFrame 'o' $feetA),
    (New-HenFrame '-' $feetA),
    (New-HenFrame 'o' $feetB),
    (New-HenFrame '^' $feetA)
)
$HenBlock.Text = $henFrames[0]
$script:henIdx = 0
$henTimer = New-Object System.Windows.Threading.DispatcherTimer
$henTimer.Interval = [TimeSpan]::FromMilliseconds(900)
$henTimer.Add_Tick({
    $script:henIdx = ($script:henIdx + 1) % $henFrames.Count
    $HenBlock.Text = $henFrames[$script:henIdx]
})
$henTimer.Start()


# ==============================================================================
# EVENTS
# ==============================================================================

$runnerTimer = New-Object System.Windows.Threading.DispatcherTimer
$runnerTimer.Interval = [TimeSpan]::FromMilliseconds(120)
$runnerTimer.Add_Tick({ Update-ActiveRun })
$runnerTimer.Start()

$window.Add_MouseLeftButtonDown({ try { $window.DragMove() } catch {} })
$CloseBtn.Add_Click({
    $henTimer.Stop()
    $runnerTimer.Stop()
    if ($script:active) { try { $script:active.PS.Stop() } catch {} }
    $window.Close()
})
$MinBtn.Add_Click({ $window.WindowState = "Minimized" })

$RunAllBtn.Add_Click({
    if ($script:runningAll -or $script:active) {
        Write-Log "A check is already running. Wait for it to finish or press Stop Run."
        return
    }
    $script:results.Clear()
    $script:selectedName = $null
    $script:queue.Clear()
    Reset-ResultPanelIdle
    foreach ($t in $ToolData) { $t.Status = "Not run"; Set-CheckDot $t "NotRun" }
    Update-Summary
    $tools = @($ToolData | Where-Object { $IncludeSlowChk.IsChecked -or -not $_.Slow })
    if ($tools.Count -eq 0) { Write-Log "No checks selected."; return }
    $script:runningAll = $true
    $script:cancelRequested = $false
    $script:runTotal = $tools.Count
    $script:runDone = 0
    $RunProgress.Minimum = 0
    $RunProgress.Maximum = $tools.Count
    $RunProgress.Value = 0
    $RunProgress.Visibility = "Visible"
    $StopBtn.IsEnabled = $true
    foreach ($t in $tools) { $script:queue.Enqueue($t) }
    $slowNote = if ($IncludeSlowChk.IsChecked) { "slow checks included" } else { "slow checks skipped" }
    Set-Status "Run All started" ("Running {0} checks ({1})." -f $tools.Count, $slowNote) "RUNNING" "#FF4FA3"
    Write-Log ("Run All started: {0} checks ({1})." -f $tools.Count, $slowNote)
    Start-NextQueued
})

$StopBtn.Add_Click({
    if (-not $script:runningAll) { return }
    $script:cancelRequested = $true
    $script:queue.Clear()
    Write-Log "Stopping Run All..."
    if ($script:active) {
        try { $script:active.PS.Stop() } catch { }
        $script:active.Sync.Done = $true
    } else {
        Finish-RunAll $true
    }
})

$ExportBtn.Add_Click({
    $base = Save-Report
    if ($base) {
        Write-Log ("Report exported. HTML: {0}.html" -f $base)
        Write-Log ("Report exported. TXT : {0}.txt" -f $base)
        Set-Status "Report exported" "HTML and TXT saved to the HennyWare Reports folder." "SAVED" "#35C58A"
        if (-not $script:active -and -not $script:runningAll) {
            Write-Log "Use Open Latest Report to view the HTML file."
        }
    } else {
        Set-Status "Nothing to export" "Run a check first. Then export the report." "IDLE" "#F2B84B"
    }
})

$LatestBtn.Add_Click({
    $p = $script:lastSavedHtml
    if (-not $p -or -not (Test-Path -LiteralPath $p)) {
        if (Test-Path -LiteralPath $reportDir) {
            $f = Get-ChildItem -LiteralPath $reportDir -Filter "HennyWare_V7_*.html" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($f) { $p = $f.FullName }
        }
    }
    if ($p -and (Test-Path -LiteralPath $p)) {
        Start-Process $p
        Write-Log "Opened latest report: $p"
    } else {
        Write-Log "No report exists yet. Run All + Save Report or Export Report first."
    }
})

$ClearBtn.Add_Click({
    if ($script:active -or $script:runningAll) {
        Write-Log "Stop the current run before clearing results."
        return
    }
    $script:results.Clear()
    $script:selectedName = $null
    foreach ($t in $ToolData) { $t.Status = "Not run"; Set-CheckDot $t "NotRun" }
    Reset-ResultPanelIdle
    Update-Summary
    Write-Log "Results cleared."
    Set-Status "Ready" "Pick a check, or run them all for a saved report." "IDLE" "#5CE1E6"
})

$ResultRerunBtn.Add_Click({
    $t = $ResultRerunBtn.Tag
    if (-not $t) { return }
    if ($script:active) {
        if (-not $script:queue.Contains($t)) { $script:queue.Enqueue($t); Write-Log "Queued check: $($t.Name)" }
        return
    }
    $script:selectedName = $t.Name
    Start-Run $t
})

$ReportsBtn.Add_Click({
    if (-not (Test-Path -LiteralPath $reportDir)) { New-Item -ItemType Directory -Path $reportDir -Force | Out-Null }
    Start-Process -FilePath $reportDir
    Write-Log "Opened reports folder."
})

$OpenRobloxBtn.Add_Click({
    $p = "$env:LOCALAPPDATA\Roblox"
    if (Test-Path -LiteralPath $p) { Start-Process -FilePath $p; Write-Log "Opened Roblox folder." }
    else { Write-Log "Roblox folder not found at $p" }
})

$OpenLogsBtn.Add_Click({
    $p = "$env:LOCALAPPDATA\Roblox\logs"
    if (Test-Path -LiteralPath $p) { Start-Process -FilePath $p; Write-Log "Opened Roblox logs." }
    else { Write-Log "No Roblox logs folder found (may have been cleared)." }
})

$OpenCmdBtn.Add_Click({
    Start-Process -FilePath "cmd.exe"
    Write-Log "Opened CMD."
})

Reset-ResultPanelIdle
Update-Summary
Write-Log "HennyWare v7 loaded with $(@($ToolData).Count) checks."
Write-Log "Checks run inside the app. Each result gets a severity label: HIGH, REVIEW, INFO or OK."
Write-Log "Everything runs locally. Nothing is downloaded or sent anywhere."
if (-not $isAdmin) { Write-Log "Not running as admin. BAM, prefetch, USN and Defender checks need it." }
Set-Status "Ready" "Pick a check, or run them all for a saved report." "IDLE" "#5CE1E6"

$window.ShowDialog() | Out-Null
