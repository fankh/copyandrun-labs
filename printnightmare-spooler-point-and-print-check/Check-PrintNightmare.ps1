# Usage: powershell -NoProfile -File .\Check-PrintNightmare.ps1 [-Demo]
# Read only. It does not change the registry or any service.
#   - Windows build and the three most recent installed updates
#   - Print Spooler service status and start type
#   - RestrictDriverInstallationToAdministrators (KB5005652): 1 or not defined means only administrators
#     can install printer drivers with Point and Print, and it overrides the Point and Print Restrictions policy.
#   - Two Point and Print policy values. The CVE-2021-34527 text says 0 or not defined is the safe setting.
#   -Demo feeds the verdict functions with sample values, to show every output.
# The file is ASCII only on purpose: Windows PowerShell 5.1 reads UTF-8 files without a BOM as ANSI.
param([switch]$Demo)

function Get-PolicyVerdict([string]$Name, $Value) {
    if ($null -eq $Value) { return "$Name = not defined (safe)" }
    if ($Value -eq 0) { return "$Name = 0 (safe)" }
    return "$Name = $Value (UNSAFE: set it back to 0)"
}

function Get-RestrictVerdict($Value) {
    if ($null -eq $Value) { return "RestrictDriverInstallationToAdministrators = not defined (admins only, safe)" }
    if ($Value -eq 1) { return "RestrictDriverInstallationToAdministrators = 1 (admins only, safe)" }
    return "RestrictDriverInstallationToAdministrators = $Value (UNSAFE: non-admins can install drivers)"
}

if ($Demo) {
    "Sample values for the verdict functions"
    Get-RestrictVerdict $null
    Get-RestrictVerdict 0
    Get-PolicyVerdict 'NoWarningNoElevationOnInstall' 0
    Get-PolicyVerdict 'NoWarningNoElevationOnInstall' 1
    Get-PolicyVerdict 'UpdatePromptSettings' 2
    Get-PolicyVerdict 'UpdatePromptSettings' $null
    return
}

$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
# ProductName in the registry still says Windows 10 on Windows 11, so the name comes from WMI.
$os = (Get-CimInstance Win32_OperatingSystem).Caption
"Windows: $os $($cv.DisplayVersion), build $($cv.CurrentBuild).$($cv.UBR)"
"Recent updates:"
Get-HotFix | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 3 |
    ForEach-Object { "  $($_.HotFixID)  $($_.InstalledOn.ToString('yyyy-MM-dd'))" }

$svc = Get-Service -Name Spooler
"Print Spooler service: status $($svc.Status), start type $($svc.StartType)"

$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint'
function Get-PolicyValue([string]$Name) {
    if (-not (Test-Path $key)) { return $null }
    return (Get-ItemProperty -Path $key -Name $Name -ErrorAction SilentlyContinue).$Name
}
Get-RestrictVerdict (Get-PolicyValue 'RestrictDriverInstallationToAdministrators')
foreach ($name in 'NoWarningNoElevationOnInstall', 'UpdatePromptSettings') {
    Get-PolicyVerdict $name (Get-PolicyValue $name)
}
