# Usage: powershell -NoProfile -File .\Lab-UnquotedService.ps1   (run as administrator)
# Creates a lab service with an unquoted path, checks it, fixes the path with quotes, checks again, then deletes everything.
# The service is never started and its svc.exe does not exist.
# The lab folder C:\CopyRunLab gives BUILTIN\Users write access on purpose, to show the WRITABLE result.
# The file is ASCII only on purpose: Windows PowerShell 5.1 reads UTF-8 files without a BOM as ANSI.
$ErrorActionPreference = 'Stop'
$svc = 'CopyRunLabSvc'
$root = 'C:\CopyRunLab'
$check = Join-Path $PSScriptRoot 'Check-UnquotedServicePath.ps1'

New-Item -ItemType Directory -Force -Path "$root\Vendor App" | Out-Null
icacls $root /grant 'BUILTIN\Users:(OI)(CI)M' | Out-Null
sc.exe create $svc binPath= "$root\Vendor App\svc.exe -k run" start= demand | Out-Null
try {
    '== 1. created with an unquoted path'
    & $check -Name $svc
    '== 2. fix: add quotes around the executable path'
    # Windows PowerShell 5.1 drops embedded quotes when it calls sc.exe, so set the registry value directly.
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$svc" -Name ImagePath -Value "`"$root\Vendor App\svc.exe`" -k run"
    (Get-CimInstance Win32_Service -Filter "Name='$svc'").PathName
    & $check -Name $svc
}
finally {
    sc.exe delete $svc | Out-Null
    Remove-Item -Recurse -Force $root
    '== 3. cleanup'
    "service exists: $([bool](Get-Service $svc -ErrorAction SilentlyContinue))  folder exists: $(Test-Path $root)"
}
