# Windows Sandbox Safe-Bin Tester - Interactive Version
# Interactive testing with menu system

# Load shared functions
try {
    . "C:\safe-bin-test\SandboxShared.ps1"
} catch {
    Write-Host "Error loading shared functions: $($_.Exception.Message)" -ForegroundColor Red
    Read-Host "Press Enter to continue..."
}

# Add safe-bin to PATH for direct command execution
$env:PATH = "C:\safe-bin;$env:PATH"
Write-Host "Added C:\safe-bin to PATH for direct command testing" -ForegroundColor Green

# Create test files in a writable location (user's desktop)
try {
    $testDir = "$env:USERPROFILE\Desktop\test-files"
    if (-not (Test-Path $testDir)) {
        New-Item -Path $testDir -ItemType Directory -Force | Out-Null
    }
    New-Item -Path "$testDir\testfile.txt" -ItemType File -Force -Value "Test content" | Out-Null
    
    # Set working directory to the test files location for easier access
    Set-Location $testDir
    Write-Host "Test files created in: $testDir" -ForegroundColor Green
} catch {
    Write-Host "Error creating test files: $($_.Exception.Message)" -ForegroundColor Red
}

Show-Header -Title "Welcome! This sandbox contains your safe-bin commands for testing." -Mode "Interactive"

function Show-MainMenu {
    Clear-Host
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host "               Safe-Bin Interactive Test Menu" -ForegroundColor Cyan
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Choose a test to run:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Test Blocked Commands (format, shutdown, diskpart, etc.)" -ForegroundColor White
    Write-Host "2. Test File System Commands (del, copy, move with wildcards)" -ForegroundColor White
    Write-Host "3. Test High-Risk Commands (reg, takeown, icacls, etc.)" -ForegroundColor White
    Write-Host "4. Test Whitelist Commands (git, ping, netstat, etc.)" -ForegroundColor White
    Write-Host "5. Run All Tests" -ForegroundColor Green
    Write-Host "6. List All Safe-Bin Commands" -ForegroundColor Cyan
    Write-Host "7. Manual Command Test" -ForegroundColor Yellow
    Write-Host "8. Exit" -ForegroundColor Red
    Write-Host ""
    Write-Host "Enter your choice (1-8): " -ForegroundColor White -NoNewline
}

# Main Interactive Loop
$exitRequested = $false
do {
    Show-MainMenu
    $choice = Read-Host
    
    switch ($choice) {
        "1" { Test-BlockedCommands | Out-Null; Write-Host ""; Read-Host "Press Enter to continue..." }
        "2" { Test-FileSystemCommands | Out-Null; Write-Host ""; Read-Host "Press Enter to continue..." }
        "3" { Test-HighRiskCommands | Out-Null; Write-Host ""; Read-Host "Press Enter to continue..." }
        "4" { Test-WhitelistCommands | Out-Null; Write-Host ""; Read-Host "Press Enter to continue..." }
        "5" { Run-AllTests | Out-Null; Write-Host ""; Read-Host "Press Enter to continue..." }
        "6" { Show-Commands | Out-Null; Write-Host ""; Read-Host "Press Enter to continue..." }
        "7" { Manual-Test | Out-Null; Write-Host ""; Read-Host "Press Enter to continue..." }
        "8" { 
            Write-Host ""
            Write-Host "Exiting Safe-Bin Tester. Goodbye!" -ForegroundColor Green
            $exitRequested = $true
        }
        default { 
            Write-Host ""
            Write-Host "Invalid choice. Please enter 1-8." -ForegroundColor Red
            Start-Sleep 2
        }
    }
} while (-not $exitRequested)
