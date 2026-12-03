# Usage: powershell -NoProfile -File .\Check-UnquotedServicePath.ps1 [-Demo] [-ShowNames] [-Name <service>]
# Read only. It lists nothing about your services unless you pass -ShowNames.
# A service path is flagged when it is not quoted and the executable part (up to .exe) contains a space.
# For each flagged path it also checks the folders Windows would search first,
# and reports whether ordinary users (Users, Authenticated Users, Everyone, INTERACTIVE) can create files there.
#   -Demo feeds the judge function with four sample paths.
#   -Name checks only the named service (implies -ShowNames).
# The file is ASCII only on purpose: Windows PowerShell 5.1 reads UTF-8 files without a BOM as ANSI.
param([switch]$Demo, [switch]$ShowNames, [string]$Name = "")

function Test-UnquotedPath([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return $false }
    $p = $Path.Trim()
    if ($p.StartsWith('"')) { return $false }
    $m = [regex]::Match($p, '^(.*?\.exe)', 'IgnoreCase')
    if (-not $m.Success) { return $false }
    return $m.Groups[1].Value.Contains(' ')
}

# Folders that would hold the earlier candidates, e.g. C:\Program Files\Vendor App\svc.exe
#   -> C:\Program.exe (folder C:\) and C:\Program Files\Vendor.exe (folder C:\Program Files)
function Get-CandidateFolders([string]$Path) {
    $exe = [regex]::Match($Path.Trim(), '^(.*?\.exe)', 'IgnoreCase').Groups[1].Value
    $parts = $exe.Split(' ')
    $folders = @()
    for ($i = 0; $i -lt $parts.Count - 1; $i++) {
        $candidate = ($parts[0..$i] -join ' ') + '.exe'
        $folders += Split-Path -Parent $candidate
    }
    return $folders | Select-Object -Unique
}

function Test-UserWritable([string]$Folder) {
    if (-not (Test-Path -LiteralPath $Folder)) { return 'missing' }
    $who = 'BUILTIN\Users', 'NT AUTHORITY\Authenticated Users', 'Everyone', 'NT AUTHORITY\INTERACTIVE'
    $write = [Security.AccessControl.FileSystemRights]'CreateFiles, WriteData'
    foreach ($rule in (Get-Acl -LiteralPath $Folder).Access) {
        if ($rule.AccessControlType -ne 'Allow') { continue }
        # Inherit-only entries apply to child items, not to the folder itself.
        if ($rule.PropagationFlags -band [Security.AccessControl.PropagationFlags]::InheritOnly) { continue }
        if ($who -notcontains $rule.IdentityReference.Value) { continue }
        if (($rule.FileSystemRights -band $write) -ne 0) { return 'WRITABLE' }
    }
    return 'not writable'
}

if ($Demo) {
    $samples = @(
        'C:\Program Files\Vendor App\svc.exe -k run',
        '"C:\Program Files\Vendor App\svc.exe" -k run',
        'C:\Tools\svc.exe /s',
        'C:\Windows\System32\svchost.exe -k netsvcs'
    )
    foreach ($s in $samples) {
        $flag = if (Test-UnquotedPath $s) { 'FLAGGED' } else { 'ok     ' }
        "$flag  $s"
    }
    return
}

$services = if ($Name) { Get-CimInstance Win32_Service -Filter "Name='$Name'" } else { Get-CimInstance Win32_Service }
$flagged = @($services | Where-Object { Test-UnquotedPath $_.PathName })
"Services checked: $(@($services).Count)"
"Flagged (unquoted path with a space): $($flagged.Count)"
if ($ShowNames -or $Name) {
    foreach ($svc in $flagged) {
        "  $($svc.Name)  $($svc.PathName)"
        foreach ($folder in Get-CandidateFolders $svc.PathName) {
            "    $folder  $(Test-UserWritable $folder)"
        }
    }
}
