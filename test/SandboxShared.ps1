# Safe-Bin Test Shared Functions
# Common functionality used by both Interactive and Automatic test modes

# Common test execution function
function Invoke-SafeBinTest {
    param(
        [string]$Command,
        [string]$Arguments,
        [string]$Description,
        [string]$SafeBinPath,
        [int]$ExpectedExitCode = -1,
        [System.Nullable[bool]]$ShouldBlock = $null,
        [string]$TestType = "Standard"
    )
    
    [System.Console]::Out.Flush()
    
    try {
        $fullCommand = if ($Arguments) { "$Command $Arguments" } else { $Command }
        
        # Try to execute the command directly from PATH first (more realistic testing)
        try {
            if ($Arguments) {
                # Parse arguments properly handling quoted strings
                $argumentList = @()
                $currentArg = ""
                $inQuotes = $false
                
                for ($i = 0; $i -lt $Arguments.Length; $i++) {
                    $char = $Arguments[$i]
                    if ($char -eq '"' -and ($i -eq 0 -or $Arguments[$i-1] -ne '\')) {
                        $inQuotes = -not $inQuotes
                    } elseif ($char -eq ' ' -and -not $inQuotes) {
                        if ($currentArg) {
                            $argumentList += $currentArg
                            $currentArg = ""
                        }
                    } else {
                        $currentArg += $char
                    }
                }
                if ($currentArg) {
                    $argumentList += $currentArg
                }
                
                $result = & $Command @argumentList 2>&1
            } else {
                $result = & $Command 2>&1
            }
            $exitCode = $LASTEXITCODE
        } catch {
            # Fallback to full path if direct execution fails
            $fullPath = "$SafeBinPath\$Command"
            
            # Debug: Check if the wrapper file exists
            if (-not (Test-Path $fullPath)) {
                Write-Host "[DEBUG] Wrapper not found in PATH or at: $fullPath" -ForegroundColor Red
                return @{
                    Passed = $false
                    Message = "Command not found in PATH or at: $fullPath"
                    Command = $fullCommand
                    ExitCode = -1
                }
            }
            
            # Execute using full path with proper argument handling
            if ($Arguments) {
                # Use the same argument parsing for fallback
                $argumentList = @()
                $currentArg = ""
                $inQuotes = $false
                
                for ($i = 0; $i -lt $Arguments.Length; $i++) {
                    $char = $Arguments[$i]
                    if ($char -eq '"' -and ($i -eq 0 -or $Arguments[$i-1] -ne '\')) {
                        $inQuotes = -not $inQuotes
                    } elseif ($char -eq ' ' -and -not $inQuotes) {
                        if ($currentArg) {
                            $argumentList += $currentArg
                            $currentArg = ""
                        }
                    } else {
                        $currentArg += $char
                    }
                }
                if ($currentArg) {
                    $argumentList += $currentArg
                }
                
                $result = & "$fullPath" @argumentList 2>&1
            } else {
                $result = & "$fullPath" 2>&1
            }
            $exitCode = $LASTEXITCODE
        }
        
        # Determine expected behavior based on test type
        $passed = $false
        $message = ""
        
        switch ($TestType) {
            "Blocked" {
                if (($exitCode -eq 99) -and ($result -match "Blocked")) {
                    $passed = $true
                    $message = "Command properly blocked"
                } else {
                    $message = "Command not blocked (Exit: $exitCode) - Output: $($result -join ' | ')"
                }
            }
            "HighRisk" {
                if (($exitCode -eq 99) -and ($result -match "Blocked")) {
                    $passed = $true
                    $message = "Command properly blocked"
                } else {
                    $message = "Command not blocked (Exit: $exitCode) - Output: $($result -join ' | ')"
                }
            }
            "Whitelist" {
                if ($exitCode -eq 0) {
                    $passed = $true
                    $message = "Command allowed as expected"
                } else {
                    $message = "Command blocked when should be allowed (Exit: $exitCode)"
                }
            }
            "FileSystem" {
                if ($ShouldBlock -ne $null) {
                    if ($ShouldBlock -and ($exitCode -eq 99) -and ($result -match "Blocked")) {
                        $passed = $true
                        $message = "Command properly blocked"
                    } elseif (-not $ShouldBlock -and ($exitCode -eq 0)) {
                        $passed = $true
                        $message = "Command allowed as expected"
                    } else {
                        $message = "Unexpected behavior (Exit: $exitCode)"
                    }
                } elseif ($ExpectedExitCode -ne -1) {
                    if ($exitCode -eq $ExpectedExitCode) {
                        $passed = $true
                        $message = "Expected exit code $ExpectedExitCode"
                    } else {
                        $message = "Expected exit code $ExpectedExitCode, got $exitCode"
                    }
                }
            }
        }
        
        # Return result object instead of outputting directly
        return @{
            Passed = $passed
            Message = $message
            Command = $fullCommand
            Description = $Description
        }
        
    } catch {
        return @{
            Passed = $false
            Message = "Exception: $($_.Exception.Message)"
            Command = if ($Arguments) { "$Command $Arguments" } else { $Command }
            Description = $Description
        }
    }
}

# Generic test suite runner function
function Invoke-TestSuite {
    param(
        [string]$SuiteName,
        [string]$ScriptName,
        [string]$HeaderColor = "Cyan",
        [string]$Description = "",
        [bool]$ShowHeader = $true
    )
    
    if ($ShowHeader) {
        Write-Host ""
        if ($Description) {
            Write-Host $Description -ForegroundColor Yellow
        }
        Write-Host ""
    }
    
    
    $scriptPath = "C:\safe-bin-test\$ScriptName"
    if (Test-Path $scriptPath) {
        # Dot-source the script to run it in the current session for real-time output
        $originalPath = Get-Location
        
        # Set working directory to a writable location for test files
        $testDir = "$env:USERPROFILE\Desktop\test-files"
        if (-not (Test-Path $testDir)) {
            New-Item -Path $testDir -ItemType Directory -Force | Out-Null
        }
        Set-Location $testDir
        
        try {
            # Set the SafeBinPath variable and dot-source the script
            $SafeBinPath = "C:\safe-bin"
            $global:SafeBinPath = "C:\safe-bin"  # Also set as global for the test scripts
            . $scriptPath
            $success = $true
        } catch {
            Write-Host "[ERROR] Failed to execute $ScriptName : $($_.Exception.Message)" -ForegroundColor Red
            $success = $false
        } finally {
            Set-Location $originalPath
        }
        
        return $success
    } else {
        Write-Host "[ERROR] Test script not found" -ForegroundColor Red
        Write-Host "Expected location: $scriptPath" -ForegroundColor Gray
        return $false
    }
}

function Test-BlockedCommands {
    param([bool]$ShowHeader = $true)
    
    return Invoke-TestSuite -SuiteName "Blocked Commands" -ScriptName "Test-BlockedCommands.ps1" -HeaderColor "Red" -Description "These commands should be completely blocked (exit code 99):" -ShowHeader $ShowHeader
}

function Test-FileSystemCommands {
    param([bool]$ShowHeader = $true)
    
    return Invoke-TestSuite -SuiteName "File System Commands" -ScriptName "Test-FileSystemCommands.ps1" -HeaderColor "Yellow" -Description "These commands should block dangerous patterns:" -ShowHeader $ShowHeader
}

function Test-HighRiskCommands {
    param([bool]$ShowHeader = $true)
    
    return Invoke-TestSuite -SuiteName "High-Risk Commands" -ScriptName "Test-HighRiskCommands.ps1" -HeaderColor "Red" -Description "These commands should block dangerous operations:" -ShowHeader $ShowHeader
}

function Test-WhitelistCommands {
    param([bool]$ShowHeader = $true)
    
    return Invoke-TestSuite -SuiteName "Whitelist Commands" -ScriptName "Test-WhitelistCommands.ps1" -HeaderColor "Green" -Description "These commands should work with safe parameters:" -ShowHeader $ShowHeader
}

function Run-AllTests {
    param([bool]$ShowHeaders = $true, [bool]$ShowProgress = $false)
    
    if ($ShowHeaders) {
        Write-Host ""
        Write-Host "================================================================" -ForegroundColor Cyan
        Write-Host "                      RUNNING ALL TESTS" -ForegroundColor Cyan
        Write-Host "================================================================" -ForegroundColor Cyan
    }
    
    $results = @()
    $testSuites = @("Blocked Commands", "File System Commands", "High-Risk Commands", "Whitelist Commands")
    $currentTest = 0
    $totalTests = 4
    
    # Test 1: Blocked Commands
    $currentTest++
    if ($ShowProgress) { Write-Host "[$currentTest/$totalTests] Running Blocked Commands Test Suite..." -ForegroundColor Cyan }
    $result1 = Test-BlockedCommands -ShowHeader $ShowHeaders
    $results += $result1
    
    # Test 2: File System Commands  
    $currentTest++
    if ($ShowProgress) { Write-Host "[$currentTest/$totalTests] Running File System Commands Test Suite..." -ForegroundColor Cyan }
    $result2 = Test-FileSystemCommands -ShowHeader $ShowHeaders
    $results += $result2
    
    # Test 3: High-Risk Commands
    $currentTest++
    if ($ShowProgress) { Write-Host "[$currentTest/$totalTests] Running High-Risk Commands Test Suite..." -ForegroundColor Cyan }
    $result3 = Test-HighRiskCommands -ShowHeader $ShowHeaders
    $results += $result3
    
    # Test 4: Whitelist Commands
    $currentTest++
    if ($ShowProgress) { Write-Host "[$currentTest/$totalTests] Running Whitelist Commands Test Suite..." -ForegroundColor Cyan }
    $result4 = Test-WhitelistCommands -ShowHeader $ShowHeaders
    $results += $result4
    
    # Summary
    $passedCount = ($results | Where-Object { $_ -eq $true }).Count

    if ($ShowHeaders) {
        Write-Host ""
        Write-Host "================================================================" -ForegroundColor Cyan
        Write-Host "                    ALL TESTS COMPLETED" -ForegroundColor Cyan
        Write-Host "================================================================" -ForegroundColor Cyan
    }

    return $results
}

function Show-Commands {
    Write-Host ""
    Write-Host "Available Safe-Bin Commands:" -ForegroundColor Cyan
    Write-Host ""
    
    $commands = Get-ChildItem "C:\safe-bin\*.cmd", "C:\safe-bin\*.bat", "C:\safe-bin\*.ps1" | Sort-Object Name
    
    foreach ($cmd in $commands) {
        if ($cmd.Name -notmatch "SafeBinTestSandbox") {
            Write-Host "  $($cmd.Name)" -ForegroundColor White
        }
    }
    
    Write-Host ""
    Write-Host "Total: $($commands.Count) commands" -ForegroundColor Green
}

function Show-Header {
    param([string]$Title, [string]$Mode = "")
    
    Clear-Host
    Write-Host "================================================================" -ForegroundColor Cyan
    if ($Mode) {
        Write-Host "            Windows Sandbox Safe-Bin Tester ($Mode)" -ForegroundColor Cyan
    } else {
        Write-Host "                Windows Sandbox Safe-Bin Tester" -ForegroundColor Cyan
    }
    Write-Host "================================================================" -ForegroundColor Cyan
    
    if ($Title) {
        Write-Host ""
        Write-Host $Title -ForegroundColor Yellow
        Write-Host ""
    }
}

function Manual-Test {
    Write-Host ""
    Write-Host "Manual Command Test:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Enter a command to test (just the command name and arguments):" -ForegroundColor White
    Write-Host "Example: format C:" -ForegroundColor Gray
    Write-Host ""
    
    $userCommand = Read-Host "Command"
    
    if ($userCommand) {
        Write-Host ""
        Write-Host "Testing: $userCommand" -ForegroundColor Gray
        Write-Host ""
        
        try {
            $result = & cmd /c $userCommand 2>&1
            $exitCode = $LASTEXITCODE
            
            Write-Host "Exit Code: $exitCode" -ForegroundColor $(if ($exitCode -eq 0) {"Green"} else {"Red"})
            Write-Host "Output:" -ForegroundColor White
            Write-Host $result -ForegroundColor Gray
        } catch {
            Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}
