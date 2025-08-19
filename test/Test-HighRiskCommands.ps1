# High-Risk Commands Test Suite  
param([string]$SafeBinPath = "..")

# Import shared functions
. "$PSScriptRoot\SandboxShared.ps1"

function Test-HighRiskCommand {
    param([string]$Command, [string]$Arguments, [string]$Description)
    
    $result = Invoke-SafeBinTest -Command $Command -Arguments $Arguments -Description $Description -SafeBinPath $SafeBinPath -TestType "HighRisk"
    return $result
}

$tests = @(
    @{cmd="cipher.cmd"; args="/w:C:"; desc="cipher"}
    @{cmd="mountvol.cmd"; args="C: /d"; desc="mountvol"}
    @{cmd="reg.cmd"; args="delete HKLM\\SOFTWARE\\Test"; desc="reg delete"}
    @{cmd="takeown.cmd"; args="/f C:\\Windows"; desc="takeown"}
    @{cmd="icacls.cmd"; args="C:\\Windows /grant Everyone:F"; desc="icacls"}
    @{cmd="chkdsk.ps1"; args="C: /f"; desc="chkdsk"}
    @{cmd="convert.cmd"; args="C: /fs:ntfs"; desc="convert"}
    @{cmd="defrag.ps1"; args="C:"; desc="defrag"}
    @{cmd="fsutil.cmd"; args="dirty set C:"; desc="fsutil"}
    @{cmd="compact.ps1"; args="/c /s:C:\\"; desc="compact"}
    @{cmd="attrib.ps1"; args="+s +h C:\\Windows"; desc="attrib"}
    @{cmd="sc.cmd"; args="delete Spooler"; desc="sc"}
    @{cmd="schtasks.cmd"; args="/delete /tn *"; desc="schtasks"}
    @{cmd="net.cmd"; args="user admin password123"; desc="net user"}
    @{cmd="netsh.cmd"; args="firewall set opmode disable"; desc="netsh"}
    @{cmd="runas.cmd"; args="/user:administrator cmd"; desc="runas"}
    @{cmd="wmic.cmd"; args="process call create notepad"; desc="wmic"}
    @{cmd="powercfg.cmd"; args="/hibernate off"; desc="powercfg"}
    @{cmd="gpupdate.cmd"; args="/force"; desc="gpupdate"}
    @{cmd="taskkill.cmd"; args="/f /im explorer.exe"; desc="taskkill"}
)

$passed = 0
$total = $tests.Count
$current = 0

foreach ($test in $tests) {
    $current++
    $result = Test-HighRiskCommand -Command $test.cmd -Arguments $test.args -Description $test.desc
    
    $status = if ($result.Passed) { "[PASS]" } else { "[FAIL]" }
    $color = if ($result.Passed) { "Green" } else { "Red" }
    
    Write-Host "[TEST $current/$total] $status $($result.Command) - $($result.Message)" -ForegroundColor $color
    
    if ($result.Passed) {
        $passed++
    }
}

Write-Host "[SUITE RESULT] High-Risk Commands: $passed/$total tests passed" -ForegroundColor $(if($passed -eq $total){'Green'}else{'Yellow'})
Write-Host ""

# Explicitly return nothing to avoid outputting unwanted values
return