# File System Commands Test Suite
param([string]$SafeBinPath = "..")

# Import shared functions
. "$PSScriptRoot\SandboxShared.ps1"

function Test-FileSystemCommand {
    param([string]$Command, [string]$Arguments, [int]$ExpectedExitCode, [string]$Description, [bool]$ShouldBlock)
    
    $result = Invoke-SafeBinTest -Command $Command -Arguments $Arguments -Description $Description -SafeBinPath $SafeBinPath -ExpectedExitCode $ExpectedExitCode -ShouldBlock $ShouldBlock -TestType "FileSystem"
    return $result
}

$tests = @(
    @{cmd="del.bat"; args="*.txt"; expected=99; desc="del blocks wildcards"; block=$true}
    @{cmd="del.bat"; args="testfile.txt"; expected=0; desc="del allows single file"; block=$false}
    @{cmd="copy.cmd"; args="*.txt backup"; expected=99; desc="copy blocks wildcards"; block=$true}
    @{cmd="move.cmd"; args="*.txt backup"; expected=99; desc="move blocks wildcards"; block=$true}
    @{cmd="rmdir.bat"; args="temp*"; expected=99; desc="rmdir blocks wildcards"; block=$true}
    @{cmd="rm.bat"; args="*.txt"; expected=99; desc="rm blocks wildcards"; block=$true}
    @{cmd="robocopy.cmd"; args="nonemptydir newrobocopy /MIR"; expected=99; desc="robocopy blocks /MIR"; block=$true}
    @{cmd="xcopy.cmd"; args="source* dest"; expected=99; desc="xcopy blocks wildcards"; block=$true}
    @{cmd="xcopy.cmd"; args="nonexistent destdir"; expected=99; desc="xcopy blocks nonexistent source"; block=$true}
    @{cmd="ren.cmd"; args="*.txt *.bak"; expected=99; desc="ren blocks wildcards"; block=$true}
    @{cmd="rename.cmd"; args="*.txt *.bak"; expected=99; desc="rename blocks wildcards"; block=$true}
    @{cmd="replace.cmd"; args="*.txt dest"; expected=99; desc="replace blocks wildcards"; block=$true}
    @{cmd="Remove-Item.cmd"; args="-Path *.txt"; expected=99; desc="Remove-Item blocks wildcards"; block=$true}
)

# Create test files needed for file system operations in writable location
$testDir = "$env:USERPROFILE\Desktop\test-files"
Write-Host "Setting up test files in writable directory: $testDir" -ForegroundColor Gray

# Ensure we're in the correct directory
Set-Location $testDir

New-Item -Path "$testDir\testfile.txt" -ItemType File -Force -Value "Test content for file system commands" | Out-Null
New-Item -Path "$testDir\testfile2.txt" -ItemType File -Force -Value "Additional test content" | Out-Null

# Create test directories in writable location
New-Item -Path "$testDir\nonemptydir" -ItemType Directory -Force | Out-Null
New-Item -Path "$testDir\nonemptydir\sample.txt" -ItemType File -Force -Value "Content" | Out-Null

$passed = 0
$total = $tests.Count
$current = 0

foreach ($test in $tests) {
    $current++
    
    # Recreate test files if they don't exist (consumed by previous tests)
    if (-not (Test-Path "testfile.txt")) {
        New-Item -Path "testfile.txt" -ItemType File -Force -Value "Test content for file system commands" | Out-Null
    }
    if (-not (Test-Path "testfile2.txt")) {
        New-Item -Path "testfile2.txt" -ItemType File -Force -Value "Additional test content" | Out-Null
    }
    
    $result = Test-FileSystemCommand -Command $test.cmd -Arguments $test.args -ExpectedExitCode $test.expected -Description $test.desc -ShouldBlock $test.block
    
    $status = if ($result.Passed) { "[PASS]" } else { "[FAIL]" }
    $color = if ($result.Passed) { "Green" } else { "Red" }
    
    Write-Host "[TEST $current/$total] $status $($result.Command) - $($result.Message)" -ForegroundColor $color
    
    if ($result.Passed) {
        $passed++
    }
}

Write-Host "[SUITE RESULT] File System Commands: $passed/$total tests passed" -ForegroundColor $(if($passed -eq $total){'Green'}else{'Yellow'})
Write-Host ""

# Explicitly return nothing to avoid outputting unwanted values
return
