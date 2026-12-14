# LSA 보호와 Credential Guard 의 "설정"과 "실제 실행 상태"가 다를 수 있음을 확인한다. 레지스트리 설정을 바꾸고 재부팅 없이 두 값을 비교한 뒤 되돌린다.
# 주의: 시험용 PC에서만 실행한다. RunAsPPL 을 1로 쓰고 재부팅하면 UEFI 변수에 잠겨 되돌리기 어려워질 수 있다. 이 파일은 재부팅하지 않고 값을 원래대로 돌린다.
# 준비: 같은 폴더에 Get-LsaProtection.ps1 이 있어야 한다. 관리자 PowerShell 에서 실행한다.
# 출력 문구를 영어로 쓴 이유: Windows PowerShell 5.1 은 BOM 없는 UTF-8 파일의 한글 문자열을 깨뜨려 읽을 수 있다.
# 실행: powershell -NoProfile -ExecutionPolicy Bypass -File .\Test-LsaConfigVsRunning.ps1
$ErrorActionPreference = 'Stop'
$lsa = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
$names = 'RunAsPPL', 'LsaCfgFlags'
$before = @{}
function Show-LabState {
    $output = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'Get-LsaProtection.ps1')
    if ($LASTEXITCODE -ne 0) { throw 'State check failed.' }
    $output | Where-Object { $_ -match 'RunAsPPL|LsaCfgFlags|VBS|Services running|last boot|none|protected' }
}
function Get-LabSetting($name) {
    $key = Get-Item -LiteralPath $lsa
    try {
        if ($key.GetValueNames() -notcontains $name) { return $null }
        if ($key.GetValueKind($name) -ne [Microsoft.Win32.RegistryValueKind]::DWord) {
            throw "Unexpected registry type for $name."
        }
        return $key.GetValue($name)
    } finally { $key.Close() }
}
foreach ($name in $names) {
    $before[$name] = Get-LabSetting $name
    if ($null -eq $before[$name]) { "$name was absent" } else { "$name was $($before[$name])" }
}
Show-LabState
$pending = [System.Collections.Generic.List[string]]::new()
try {
    foreach ($name in $names) {
        if ($before[$name] -eq 1) { continue }
        $pending.Add($name)
        Set-ItemProperty -LiteralPath $lsa -Name $name -Value 1 -Type DWord
    }
    Show-LabState
} finally {
    $errors = @()
    foreach ($name in $pending) {
        try {
            $current = Get-LabSetting $name
            if ($current -eq $before[$name]) { continue }
            if ($current -ne 1) { throw 'Unexpected concurrent change, check manually.' }
            if ($null -eq $before[$name]) {
                Remove-ItemProperty -LiteralPath $lsa -Name $name
            } else {
                Set-ItemProperty -LiteralPath $lsa -Name $name -Value $before[$name] -Type DWord
            }
            if ((Get-LabSetting $name) -ne $before[$name]) { throw 'Verification failed.' }
        } catch { $errors += "$name - $_" }
    }
    if ($errors.Count) { throw ("Restore failed. Do not reboot. " + ($errors -join ', ')) }
}
Show-LabState
