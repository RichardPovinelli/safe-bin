# Windows Sandbox Safe-Bin Tester - Automatic Version
# Runs comprehensive tests automatically without user interaction

# Load shared functions
. "C:\safe-bin-test\SandboxShared.ps1"

# Add safe-bin to PATH for direct command execution
$env:PATH = "C:\safe-bin;$env:PATH"
Write-Host "Added C:\safe-bin to PATH for direct command testing" -ForegroundColor Green

# Create test files in a writable location (user's desktop)
$testDir = "$env:USERPROFILE\Desktop\test-files"
if (-not (Test-Path $testDir)) {
    New-Item -Path $testDir -ItemType Directory -Force | Out-Null
}
New-Item -Path "$testDir\testfile.txt" -ItemType File -Force -Value "Test content" | Out-Null

# Set working directory to the test files location for easier access  
Set-Location $testDir

Show-Header -Title "Running comprehensive automatic tests..." -Mode "Automatic"

function Start-ComprehensiveTest {
    $testResults = @()
    $overallSuccess = $true
    
    # Run all tests with progress indicators
    $results = Run-AllTests -ShowHeaders $false -ShowProgress $true
    
    # Process results
    $testSuites = @("Blocked Commands", "File System Commands", "High-Risk Commands", "Whitelist Commands")
    for ($i = 0; $i -lt $results.Count; $i++) {
        if ($results[$i]) {
            $testResults += "(PASS) $($testSuites[$i]) Test: COMPLETED"
        } else {
            $testResults += "(FAIL) $($testSuites[$i]) Test: ERROR"
            $overallSuccess = $false
        }
    }
    
    # Final Results Summary
    Write-Host ""
    
    Write-Host ""
    if ($overallSuccess) {
        Write-Host "OVERALL RESULT: ALL TESTS PASSED" -ForegroundColor Green
    } else {
        Write-Host "OVERALL RESULT: SOME TESTS FAILED" -ForegroundColor Red
    }

    Write-Host ""
    Write-Host "Automatic testing completed." -ForegroundColor Yellow
}

# Run the comprehensive test
Start-ComprehensiveTest
