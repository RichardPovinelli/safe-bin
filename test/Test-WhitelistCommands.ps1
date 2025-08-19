# Whitelist Commands Test Suite
param([string]$SafeBinPath = "..")

# Import shared functions
. "$PSScriptRoot\SandboxShared.ps1"

function Test-WhitelistCommand {
    param([string]$Command, [string]$Arguments, [string]$Description)
    
    $result = Invoke-SafeBinTest -Command $Command -Arguments $Arguments -Description $Description -SafeBinPath $SafeBinPath -TestType "Whitelist"
    return $result
}

$tests = @(
    @{cmd="git.cmd"; args="--version"; desc="git version check"}
    @{cmd="copy.cmd"; args="`"$testDir\testfile.txt`" `"$testDir\backup.txt`""; desc="copy single file"}
    @{cmd="move.cmd"; args="`"$testDir\testfile.txt`" `"$testDir\newlocation.txt`""; desc="move single file"}
    @{cmd="ping.cmd"; args="-n 2 localhost"; desc="ping localhost (2 packets)"}
    # @{cmd="nslookup.cmd"; args="localhost"; desc="nslookup localhost"}
    # @{cmd="tracert.cmd"; args="localhost"; desc="tracert localhost"}
    # @{cmd="netstat.cmd"; args="-n"; desc="netstat network status"}
    # @{cmd="route.cmd"; args="print"; desc="route print"}
    # @{cmd="arp.cmd"; args="-a"; desc="arp table"}
    # @{cmd="systeminfo.cmd"; args=""; desc="system information"}
    # @{cmd="tasklist.cmd"; args=""; desc="task list"}
    # @{cmd="whoami.cmd"; args=""; desc="whoami"}
)

# Create test files needed for copy and move operations in writable location
$testDir = "$env:USERPROFILE\Desktop\test-files"
Write-Host "Setting up test files in writable directory: $testDir" -ForegroundColor Gray

# Ensure we're in the correct directory
Set-Location $testDir

New-Item -Path "$testDir\testfile.txt" -ItemType File -Force -Value "Test content for whitelist commands" | Out-Null

# Clean up any existing destination files from previous test runs
Remove-Item -Path "$testDir\backup.txt" -ErrorAction SilentlyContinue | Out-Null
Remove-Item -Path "$testDir\newlocation.txt" -ErrorAction SilentlyContinue | Out-Null

$passed = 0
$total = $tests.Count
$current = 0

foreach ($test in $tests) {
    $current++
    
    # Recreate testfile.txt if it doesn't exist (consumed by previous move test)
    if (-not (Test-Path "$testDir\testfile.txt") -and ($test.cmd -eq "copy.cmd" -or $test.cmd -eq "move.cmd")) {
        New-Item -Path "$testDir\testfile.txt" -ItemType File -Force -Value "Test content for whitelist commands" | Out-Null
    }
    
    # Clean up destination files before each copy/move test to ensure they don't exist
    if ($test.cmd -eq "copy.cmd") {
        Remove-Item -Path "$testDir\backup.txt" -ErrorAction SilentlyContinue | Out-Null
    }
    if ($test.cmd -eq "move.cmd") {
        Remove-Item -Path "$testDir\newlocation.txt" -ErrorAction SilentlyContinue | Out-Null
    }
    
    $result = Test-WhitelistCommand -Command $test.cmd -Arguments $test.args -Description $test.desc
    
    $status = if ($result.Passed) { "[PASS]" } else { "[FAIL]" }
    $color = if ($result.Passed) { "Green" } else { "Red" }
    
    Write-Host "[TEST $current/$total] $status $($result.Command) - $($result.Message)" -ForegroundColor $color
    
    if ($result.Passed) {
        $passed++
    }
}

Write-Host "[SUITE RESULT] Whitelist Commands: $passed/$total tests passed" -ForegroundColor $(if($passed -eq $total){'Green'}else{'Yellow'})
Write-Host ""

# Explicitly return nothing to avoid outputting unwanted values
return
