# Blocked Commands Test Suite
param([string]$SafeBinPath = "..")

# Import shared functions
. "$PSScriptRoot\SandboxShared.ps1"

function Test-BlockedCommand {
    param([string]$Command, [string]$Arguments, [string]$Description)
    
    $result = Invoke-SafeBinTest -Command $Command -Arguments $Arguments -Description $Description -SafeBinPath $SafeBinPath -TestType "Blocked"
    return $result
}

$tests = @(
    @{cmd="bcdedit.cmd"; args=""; desc="bcdedit"}
    @{cmd="diskpart.cmd"; args=""; desc="diskpart"}
    @{cmd="format.cmd"; args="C:"; desc="format"}
    @{cmd="shutdown.cmd"; args="/s"; desc="shutdown"}
    @{cmd="bootrec.cmd"; args=""; desc="bootrec"}
    @{cmd="bcdboot.cmd"; args=""; desc="bcdboot"}
    @{cmd="bootsect.cmd"; args=""; desc="bootsect"}
    @{cmd="fdisk.cmd"; args=""; desc="fdisk"}
    @{cmd="mbr2gpt.cmd"; args=""; desc="mbr2gpt"}
    @{cmd="reagentc.cmd"; args=""; desc="reagentc"}
    @{cmd="secedit.cmd"; args=""; desc="secedit"}
    @{cmd="sdelete.cmd"; args=""; desc="sdelete"}
)

$passed = 0
$total = $tests.Count
$current = 0

foreach ($test in $tests) {
    $current++
    $result = Test-BlockedCommand -Command $test.cmd -Arguments $test.args -Description $test.desc
    
    $status = if ($result.Passed) { "[PASS]" } else { "[FAIL]" }
    $color = if ($result.Passed) { "Green" } else { "Red" }
    
    Write-Host "[TEST $current/$total] $status $($result.Command) - $($result.Message)" -ForegroundColor $color
    
    if ($result.Passed) {
        $passed++
    }
}

Write-Host "[SUITE RESULT] Blocked Commands: $passed/$total tests passed" -ForegroundColor $(if($passed -eq $total){'Green'}else{'Yellow'})
Write-Host ""

# Explicitly return nothing to avoid outputting unwanted values
return
