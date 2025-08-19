# Safe Testing Guide for Safe-Bin System

This document outlines multiple approaches to safely test your safe-bin command wrappers without risking damage to your system.

## 🛡️ Safety Levels (Current Implementation)

### Level 1: Windows Sandbox (Highest Safety - AUTOMATED)
**Completely isolated environment with automatic startup and interactive menu**

```powershell
# Launch through main interface
.\TestLauncher.ps1    # Choose option 1

# OR launch directly
cmd /c "start SafeBinTestSandbox.wsb"
```

**What happens automatically:**
1. Windows Sandbox opens with mapped directories
2. Command prompt appears with auto-startup
3. SandboxStartup.bat provides interactive menu:
   - Automatic tests (validates multiple commands)
   - Manual testing mode (guided command prompt)
   - List all commands (shows available wrappers)
4. Environment is pre-configured with correct PATH

**Pros:**
- ✅ Complete isolation from host system
- ✅ Automatic cleanup when closed
- ✅ No risk to your files or system
- ✅ Interactive guided testing
- ✅ Auto-startup eliminates manual setup
- ✅ Works on Windows 10/11 Pro+

**Cons:**
- ❌ Requires Windows 10/11 Pro/Enterprise/Education
- ❌ Requires Hyper-V capability
- ❌ Auto-startup may need manual trigger on some Windows 10 versions

### Level 2: Mock System (High Safety - DEVELOPMENT)
**Fake dangerous commands that log actions without executing**

```powershell
# Through main launcher
.\TestLauncher.ps1    # Choose option 2

# Direct execution
.\AlternativeTester.bat  # Choose mock system option
```

**How it works:**
- Creates fake executables (format.exe, shutdown.exe, etc.) in mock-system/
- Temporarily modifies PATH to find fake commands first
- Dangerous commands show "[MOCK]" output instead of executing
- Safe commands work normally through your safe-bin wrappers

**Pros:**
- ✅ Works on any Windows version
- ✅ No dangerous commands executed
- ✅ Logs what would have been executed
- ✅ Quick setup and teardown
- ✅ Perfect for automated testing/CI

**Cons:**
- ❌ Less realistic testing environment
- ❌ May miss some OS-level interactions

### Level 3: Quick Validation (Medium Safety - VERIFICATION)
**Essential tests on real system with safe-bin protection**

```powershell
# Through main launcher
.\TestLauncher.ps1    # Choose option 3

# Direct execution
.\QuickTest.bat
```

**What it tests:**
- Key dangerous commands (format, shutdown, diskpart)
- Safe commands (git, cipher with safe operations)
- Validates exit codes and blocking behavior
- Fast execution for quick verification

**Pros:**
- ✅ Fast execution (under 30 seconds)
- ✅ Tests real safe-bin protection
- ✅ Good for CI/CD pipelines
- ✅ No setup required

**Cons:**
- ⚠️ Runs on real system (though protected)
- ❌ Limited command coverage

### Level 4: Manual Testing (Medium Safety - CAREFUL)
**Individual command testing with guidance**

```powershell
# Through main launcher
.\TestLauncher.ps1    # Choose option 4
```

**What it provides:**
- Guided command prompt with safety warnings
- Suggested safe and dangerous commands to test
- Real-time verification of command blocking
- Educational for understanding safe-bin behavior

**Pros:**
- ✅ Educational and interactive
- ✅ Test specific edge cases
- ✅ Real-time feedback
- ✅ Flexible testing approach

**Cons:**
- ⚠️ Requires careful manual execution
- ⚠️ Risk of typos or mistakes
- ❌ Time-consuming for comprehensive testing

## � Current Implementation Features

### Automated Windows Sandbox (Latest)
- **Auto-startup**: SandboxStartup.bat runs automatically when sandbox opens
- **Interactive menu**: Choose automated tests, manual mode, or command listing
- **Pre-configured environment**: PATH and working directory set up automatically
- **PowerShell compatibility**: Fixed launch issues using `cmd /c "start ..."`
- **Windows 10 compatibility**: Uses `cmd /c "start cmd /k ..."` for command visibility

### Comprehensive Test Coverage
- **50+ safe-bin commands**: Covers all dangerous Windows commands
- **Multiple test categories**: File system, boot/recovery, system config, network
- **Whitelist validation**: Tests both blocked and allowed operations
- **Exit code verification**: Confirms proper blocking (exit code 99)

### Multiple Launcher Options
- **TestLauncher.ps1**: Main interactive PowerShell launcher with environment detection
- **QuickTest.bat**: Fast batch launcher for essential tests
- **AlternativeTester.bat**: Comprehensive fallback with all safety levels
- **Individual test modules**: Specialized tests for specific command categories

### Smart Environment Detection
- **Windows Sandbox availability**: Auto-detects and configures sandbox environment
- **Mock system status**: Creates and manages fake dangerous commands
- **Safe-bin readiness**: Validates command wrapper availability
- **Fallback options**: Provides alternatives when preferred methods unavailable

## 🔧 Setup and Configuration

### Automatic Setup (Recommended)
```powershell
# One command does everything
.\TestLauncher.ps1
```

**What happens:**
1. Detects available testing environments
2. Creates configurations automatically
3. Offers appropriate options based on your system
4. Handles all setup behind the scenes

### Windows Sandbox Manual Setup
```powershell
# Only needed if automatic setup fails
# 1. Enable Windows Sandbox (as Administrator)
Enable-WindowsOptionalFeature -Online -FeatureName Containers-DisposableClientVM

# 2. Launch configured sandbox
cmd /c "start SafeBinTestSandbox.wsb"

# 3. If auto-startup fails in sandbox:
C:\safe-bin-test\SandboxStartup.bat
```

### Mock System Manual Setup
```powershell
# Create fake dangerous commands
.\AlternativeTester.bat    # Choose mock system option

# OR through main launcher
.\TestLauncher.ps1       # Choose option 2
```

3. Check execution log:
   ```bash
   type mock-system\execution.log
   ```

### VM Setup

1. Install VM software (VirtualBox, VMware, Hyper-V)
2. Create Windows VM
3. Install Windows in VM
4. Copy safe-bin folder to VM
5. Run tests inside VM

## 🧪 Test Execution Options

### Command Line Options

```powershell
# Maximum safety with mock system
.\Run-SafeBinTests.ps1 -UseMockSystem

# Verbose output with mock system
.\Run-SafeBinTests.ps1 -UseMockSystem -Verbose

# Stop on first error
.\Run-SafeBinTests.ps1 -UseMockSystem -StopOnFirstError

# Real system with confirmation
.\Run-SafeBinTests.ps1 -ConfirmDangerous

# Real system with all safeguards (NOT RECOMMENDED)
.\Run-SafeBinTests.ps1 -ConfirmDangerous -Verbose
```

### Batch File Options

```bash
# Simple safe testing
RunSafeTests.bat

# Original tests (with safety prompts)
RunTests.bat
```

## 🔍 What Each Test Validates

### Blocking Tests
- Commands return exit code 99
- Error messages contain "Blocked"
- No actual dangerous operations occur

### Whitelist Tests
- Safe operations succeed (exit code 0)
- Dangerous operations blocked (exit code 99)
- Proper argument parsing

### File System Tests
- Deletion requires confirmation
- Dangerous paths blocked
- Safe operations allowed

## 📋 Safety Checklist

Before running tests:

- [ ] Choose appropriate safety level
- [ ] Backup important data (if using real system)
- [ ] Test in isolated environment first
- [ ] Check test output for failures
- [ ] Verify no dangerous commands executed

## 🚨 Emergency Procedures

If something goes wrong during testing:

1. **Immediately stop the test process**
   - Ctrl+C in command window
   - Close PowerShell window

2. **Check what executed**
   - Look at mock-system\execution.log
   - Check Windows Event Viewer
   - Review command history

3. **Assess damage**
   - Check critical system files
   - Verify important data intact
   - Run system file checker: `sfc /scannow`

4. **Recovery options**
   - Restore from backup
   - System Restore point
   - VM snapshot restore

## 📊 Test Result Interpretation

### Good Results
- All dangerous commands blocked (exit 99)
- All safe operations succeed (exit 0)
- No entries in mock execution log

### Warning Signs
- Commands succeeding when they should be blocked
- Wrong exit codes
- Real dangerous commands in execution log

### Critical Issues
- Dangerous commands actually executing
- System files being modified
- Security protections bypassed

## 🎯 Recommended Testing Workflow

1. **Start with Windows Sandbox** (if available)
2. **Test with mock system** for development
3. **Use VM for comprehensive testing**
4. **Only use real system** after thorough testing

Remember: The goal is to verify your safe-bin system works WITHOUT risking your actual system!
