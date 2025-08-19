# Safe-Bin Test Launcher - Sandbox-Only Edition
# Automatic and interactive testing in Windows Sandbox

# Custom parameter handling to support unknown parameters
param()

# Parse command line arguments manually
$AutoTest = $false
$Help = $false
$UnknownParams = @()

foreach ($arg in $args) {
    switch -Regex ($arg) {
        '(?i)^(-AutoTest|--autotest)$' { $AutoTest = $true }
        '(?i)^(-Help|--help)$' { $Help = $true }
        default { $UnknownParams += $arg }
    }
}

$Host.UI.RawUI.WindowTitle = "Safe-Bin Test Launcher"

function Write-Header {
    param([string]$Title)
    Clear-Host
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host "                 Safe-Bin Test Launcher" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host $Title -ForegroundColor Yellow
    Write-Host ""
}

function Show-Help {
    Write-Header "Help Information"
    Write-Host "Usage:" -ForegroundColor White
    Write-Host "  .\TestLauncher.ps1              - Launch interactive sandbox testing menu" -ForegroundColor Gray
    Write-Host "  .\TestLauncher.ps1 -AutoTest    - Launch sandbox and run all tests automatically" -ForegroundColor Gray
    Write-Host "  .\TestLauncher.ps1 -Help        - Show this help information" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Alternative formats:" -ForegroundColor White
    Write-Host "  .\TestLauncher.ps1 --autotest   - Same as -AutoTest" -ForegroundColor Gray
    Write-Host "  .\TestLauncher.ps1 --help       - Same as -Help" -ForegroundColor Gray
    Write-Host ""
    Write-Host "All testing is performed in Windows Sandbox for complete safety." -ForegroundColor Green
    Write-Host ""
    exit 0
}

# Handle unknown parameters
if ($UnknownParams.Count -gt 0) {
    Write-Host "Error: Unknown parameter(s): $($UnknownParams -join ', ')" -ForegroundColor Red
    Write-Host ""
    Show-Help
}

function Test-Prerequisites {
    $status = @{}
    
    # Check Windows Sandbox
    try {
        # Try different methods to check Windows Sandbox availability
        $sandboxFeature = $null
        try {
            $sandboxFeature = Get-WindowsOptionalFeature -Online -FeatureName "Containers-DisposableClientVM" -ErrorAction Stop
            $status.WindowsSandbox = ($sandboxFeature.State -eq "Enabled")
            $status.WindowsSandboxReason = if ($sandboxFeature.State -eq "Enabled") { "Feature enabled" } else { "Feature disabled" }
        } catch {
            # If feature check fails (requires elevation), try alternative method
            if ($_.Exception.Message -match "elevation") {
                # Check if WindowsSandbox.exe exists as a fallback
                if (Test-Path "$env:WINDIR\System32\WindowsSandbox.exe") {
                    $status.WindowsSandbox = $true
                    $status.WindowsSandboxReason = "Executable found (elevation required for detailed check)"
                } else {
                    $status.WindowsSandbox = $false
                    $status.WindowsSandboxReason = "Executable not found"
                }
            } else {
                $status.WindowsSandbox = $false
                $status.WindowsSandboxReason = "Feature check failed: $($_.Exception.Message)"
            }
        }
    } catch {
        $status.WindowsSandbox = $false
        $status.WindowsSandboxReason = "Check failed: $($_.Exception.Message)"
    }
    
    # Check Safe-Bin Commands exist
    $safeBinPath = ".."
    $totalCommands = 0
    $foundCommands = 0
    
    # Count all .cmd, .bat, and .ps1 files in safe-bin directory
    $commandFiles = Get-ChildItem $safeBinPath -Filter "*.cmd" -File
    $commandFiles += Get-ChildItem $safeBinPath -Filter "*.bat" -File  
    $commandFiles += Get-ChildItem $safeBinPath -Filter "*.ps1" -File
    
    foreach ($file in $commandFiles) {
        # Skip test directory and config files
        if ($file.Name -notmatch "SafeBinTestSandbox|test") {
            $totalCommands++
            if (Test-Path (Join-Path $safeBinPath $file.Name)) { 
                $foundCommands++
            }
        }
    }
    
    $status.SafeBinCommands = $foundCommands -gt 0
    $status.SafeBinCommandsReason = "$foundCommands command wrappers found"
    
    # Check Sandbox Configuration
    $status.SandboxConfig = (Test-Path ".\SafeBinTestSandbox-Interactive.wsb") -and (Test-Path ".\SafeBinTestSandbox-Automatic.wsb")
    $status.SandboxConfigReason = if ($status.SandboxConfig) { "Interactive and Automatic configuration files exist" } else { "Missing SafeBinTestSandbox-Interactive.wsb or SafeBinTestSandbox-Automatic.wsb" }
    
    # Check Test Scripts
    $testScripts = @("SandboxStartup-Interactive.ps1", "SandboxStartup-Automatic.ps1", "Test-BlockedCommands.ps1", "Test-FileSystemCommands.ps1", "Test-HighRiskCommands.ps1", "Test-WhitelistCommands.ps1")
    $foundScripts = 0
    foreach ($script in $testScripts) {
        if (Test-Path ".\$script") { $foundScripts++ }
    }
    $status.TestScripts = $foundScripts -eq $testScripts.Count
    $status.TestScriptsReason = "$foundScripts/$($testScripts.Count) test scripts found"
    
    return $status
}

function Show-EnvironmentStatus {
    param($Status)
    
    Write-Host "Environment Status:" -ForegroundColor White
    Write-Host "==================" -ForegroundColor White
    
    if ($Status.WindowsSandbox) {
        Write-Host "[OK] Windows Sandbox: Available ($($Status.WindowsSandboxReason))" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] Windows Sandbox: Not Available ($($Status.WindowsSandboxReason))" -ForegroundColor Red
    }
    
    if ($Status.SafeBinCommands) {
        Write-Host "[OK] Safe-Bin Commands: Ready ($($Status.SafeBinCommandsReason))" -ForegroundColor Green
    } else {
        Write-Host "[WARN] Safe-Bin Commands: Issues ($($Status.SafeBinCommandsReason))" -ForegroundColor Yellow
    }
    
    if ($Status.SandboxConfig) {
        Write-Host "[OK] Sandbox Configuration: Ready ($($Status.SandboxConfigReason))" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] Sandbox Configuration: Missing ($($Status.SandboxConfigReason))" -ForegroundColor Red
    }
    
    if ($Status.TestScripts) {
        Write-Host "[OK] Test Scripts: Ready ($($Status.TestScriptsReason))" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] Test Scripts: Missing ($($Status.TestScriptsReason))" -ForegroundColor Red
    }
    
    Write-Host ""
    return ($Status.WindowsSandbox -and $Status.SandboxConfig)
}

function Test-SandboxRunning {
    # Check if Windows Sandbox is already running
    try {
        # Check for Windows Sandbox specific processes
        $sandboxProcesses = Get-Process -Name "WindowsSandboxServer" -ErrorAction SilentlyContinue
        if ($sandboxProcesses) {
            return $true
        }
        
        # Also check for the main Windows Sandbox client process
        $sandboxClientProcesses = Get-Process -Name "WindowsSandboxClient" -ErrorAction SilentlyContinue
        if ($sandboxClientProcesses) {
            return $true
        }
        
        # Check for WindowsSandbox.exe process
        $sandboxExeProcesses = Get-Process -Name "WindowsSandbox" -ErrorAction SilentlyContinue
        if ($sandboxExeProcesses) {
            return $true
        }
        
        # Alternative method: Check for any process with MainWindowTitle containing "Windows Sandbox"
        $allProcesses = Get-Process | Where-Object { 
            $_.MainWindowTitle -and $_.MainWindowTitle -like "*Windows Sandbox*" 
        }
        if ($allProcesses) {
            return $true
        }
        
        return $false
    } catch {
        # If we can't check processes, assume not running
        return $false
    }
}

function Start-SandboxTest {
    param([bool]$AutoMode = $false)
    
    # Check if Windows Sandbox is already running
    if (Test-SandboxRunning) {
        Write-Host ""
        Write-Host "Windows Sandbox is already running!" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Options:" -ForegroundColor White
        Write-Host "1. Wait 5 seconds and check again" -ForegroundColor Gray
        Write-Host "2. Close the existing sandbox and start a new one" -ForegroundColor Gray
        Write-Host "3. Continue with the existing sandbox" -ForegroundColor Gray
        Write-Host "4. Cancel and exit" -ForegroundColor Gray
        Write-Host ""
        
        do {
            $choice = Read-Host "Enter your choice (1-4)"
            switch ($choice) {
                "1" {
                    Write-Host "Waiting 5 seconds for sandbox to close..." -ForegroundColor Yellow
                    Start-Sleep 5
                    if (Test-SandboxRunning) {
                        Write-Host "Sandbox is still running after waiting." -ForegroundColor Yellow
                        # Continue the loop without showing the full options menu again
                    } else {
                        Write-Host "Sandbox appears to have closed. Proceeding to launch..." -ForegroundColor Green
                        break  # Exit the loop and continue with launching
                    }
                }
                "2" {
                    Write-Host "Closing existing sandbox..." -ForegroundColor Yellow
                    try {
                        # Close existing sandbox processes
                        Get-Process -Name "WindowsSandboxServer" -ErrorAction SilentlyContinue | Stop-Process -Force
                        Get-Process -Name "WindowsSandboxClient" -ErrorAction SilentlyContinue | Stop-Process -Force
                        Get-Process -Name "WindowsSandbox" -ErrorAction SilentlyContinue | Stop-Process -Force
                        
                        # Also close any processes with Windows Sandbox in the title
                        Get-Process | Where-Object { 
                            $_.MainWindowTitle -and $_.MainWindowTitle -like "*Windows Sandbox*" 
                        } | Stop-Process -Force -ErrorAction SilentlyContinue
                        
                        Start-Sleep 3  # Give it more time to close
                        Write-Host "Existing sandbox closed." -ForegroundColor Green
                        break
                    } catch {
                        Write-Host "Warning: Could not close existing sandbox: $($_.Exception.Message)" -ForegroundColor Yellow
                        Write-Host "You may need to close it manually." -ForegroundColor Gray
                        break
                    }
                }
                "3" {
                    Write-Host "Continuing with existing sandbox. You can manually run tests inside it." -ForegroundColor Green
                    return $true
                }
                "4" {
                    Write-Host "Operation cancelled." -ForegroundColor Gray
                    return $false
                }
                default {
                    Write-Host "Invalid choice. Please enter 1, 2, 3, or 4." -ForegroundColor Red
                }
            }
        } while ($choice -notin @("2", "3", "4") -or ($choice -eq "1" -and (Test-SandboxRunning)))
    }
    
    Write-Host "Starting Windows Sandbox..." -ForegroundColor Yellow
    
    if ($AutoMode) {
        Write-Host "Auto-test mode: Will run comprehensive tests automatically" -ForegroundColor Green
        
        try {
            Start-Process ".\SafeBinTestSandbox-Automatic.wsb" -Wait
        } catch {
            Write-Host "Error starting sandbox: $($_.Exception.Message)" -ForegroundColor Red
            return $false
        }
    } else {
        Write-Host "Interactive mode: Will show test menu in sandbox" -ForegroundColor Green
        try {
            Start-Process ".\SafeBinTestSandbox-Interactive.wsb"
            
            # Wait longer for the sandbox to start, then bring it to focus
            Start-Sleep 8
            Add-Type -TypeDefinition @"
                using System;
                using System.Runtime.InteropServices;
                public class Win32 {
                    [DllImport("user32.dll")]
                    public static extern bool SetForegroundWindow(IntPtr hWnd);
                    [DllImport("user32.dll")]
                    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);
                }
"@
            
            # Try to find and focus the Windows Sandbox window
            $maxAttempts = 10
            $attempt = 0
            do {
                Start-Sleep 1
                $sandboxWindow = [Win32]::FindWindow($null, "Windows Sandbox")
                if ($sandboxWindow -ne [IntPtr]::Zero) {
                    [Win32]::SetForegroundWindow($sandboxWindow) | Out-Null
                    Write-Host "Sandbox window brought to focus." -ForegroundColor Green
                    break
                }
                $attempt++
            } while ($attempt -lt $maxAttempts)
            
        } catch {
            Write-Host "Error starting sandbox: $($_.Exception.Message)" -ForegroundColor Red
            return $false
        }
    }
    
    return $true
}

function Show-UnknownParameterError {
    param([string]$ErrorMessage = "")
    
    Write-Header "Invalid Parameter"
    if ($ErrorMessage) {
        Write-Host "Error: $ErrorMessage" -ForegroundColor Red
    } else {
        Write-Host "Error: Unknown or invalid parameter specified" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Valid parameters are:" -ForegroundColor Yellow
    Write-Host "  -AutoTest  or  --autotest" -ForegroundColor White
    Write-Host "  -Help      or  --help" -ForegroundColor White
    Write-Host ""
    Write-Host "Showing help information below:" -ForegroundColor Cyan
    Write-Host ""
    
    Show-Help
}

# Main Script Logic
# Check for unknown parameters and handle help
if ($Help) {
    Show-Help
}

Write-Header "Sandbox Testing System"

# Check prerequisites
$status = Test-Prerequisites
$canProceed = Show-EnvironmentStatus $status

if (-not $canProceed) {
    Write-Host ""
    Write-Host "Critical components are missing. Cannot proceed with testing." -ForegroundColor Red
    Write-Host ""
    if (-not $status.WindowsSandbox) {
        Write-Host "To enable Windows Sandbox:" -ForegroundColor Yellow
        Write-Host "1. Open 'Turn Windows features on or off'" -ForegroundColor Gray
        Write-Host "2. Enable 'Windows Sandbox'" -ForegroundColor Gray
        Write-Host "3. Restart your computer" -ForegroundColor Gray
    }
    Write-Host ""
    pause
    exit 1
}

if ($AutoTest) {
    Write-Host ""
    Write-Host "Launching automatic comprehensive test in Windows Sandbox..." -ForegroundColor Green
    Write-Host "This will run all test suites without user interaction." -ForegroundColor Yellow
    Write-Host ""
    
    if (Start-SandboxTest -AutoMode $true) {
        Write-Host "Sandbox testing completed." -ForegroundColor Green
    } else {
        Write-Host "Failed to start sandbox testing." -ForegroundColor Red
        exit 1
    }
} else {
    # Interactive mode
    Write-Host ""
    Write-Host "Launching Windows Sandbox with interactive test menu..." -ForegroundColor Green
    
    if (Start-SandboxTest -AutoMode $false) {
        Write-Host "Sandbox launched successfully." -ForegroundColor Green
    } else {
        Write-Host "Failed to launch sandbox." -ForegroundColor Red
        exit 1
    }
}
