# Safe-Bin Testing - Complete Guide

## 🚀 Quick Start (Easiest)

**Just run the main launcher - it detects and offers all available testing o2. **Commands not found**: Ensure safe-bin directory is in PATH or use relative paths
3. **Mock system not working**: Run `.\TestLauncher.ps1` and choose option 2 to recreate

## 🎉 Recommended Workflow

1. **Start with**: `.\TestLauncher.ps1` (comprehensive options):**

```bash
# PowerShell Interactive Launcher (Recommended)
.\TestLauncher.ps1

# Quick Batch Launcher
.\QuickTest.bat

# Comprehensive Fallback Tester
.\AlternativeTester.bat
```

## 🛡️ Testing Options (Choose Your Safety Level)

### 1. Windows Sandbox ⭐ **SAFEST - Complete Isolation**
- **Fully automated** with interactive test menu
- **Complete isolation** from your main system
- **Auto-startup script** guides you through testing
- **Zero risk** to your files

**How to launch:**
```bash
# Through TestLauncher.ps1 (Option 1)
# OR manually:
cmd /c "start SafeBinTestSandbox.wsb"
```

**What happens:**
1. Sandbox opens with command prompt
2. SandboxStartup.bat runs automatically 
3. Interactive menu offers automated or manual testing
4. Your safe-bin commands are pre-configured and ready

### 2. Mock System ⭐ **SAFE - Fake Dangerous Commands**
- **Fake dangerous commands** that just log actions
- **No real operations** performed
- **Perfect for development and CI/CD**

```bash
.\TestLauncher.ps1     # Choose option 2
```

### 3. Quick Validation ⭐ **FAST - Essential Tests**
- **Test key commands** only
- **Real system** with safe-bin protection
- **Good for quick verification**

```bash
.\TestLauncher.ps1     # Choose option 3
.\QuickTest.bat          # Direct quick test
```

### 4. Manual Testing ⚠️ **CAREFUL - Individual Commands**
- **Guided individual testing**
- **Real system** with confirmation prompts
- **Use with caution**

```bash
.\TestLauncher.ps1     # Choose option 4
```

## 📁 Available Test Scripts

| Script | Purpose | Safety Level | Status |
|--------|---------|--------------|--------|
| `TestLauncher.ps1` | **Main Interactive Launcher** | ⭐⭐⭐ | ✅ Current |
| `SafeBinTestSandbox.wsb` | **Windows Sandbox Config** | ⭐⭐⭐ | ✅ Auto-startup |
| `SandboxStartup.bat` | **Sandbox Test Menu** | ⭐⭐⭐ | ✅ Interactive |
| `QuickTest.bat` | Fast validation | ⭐⭐ | ✅ Current |
| `AlternativeTester.bat` | Comprehensive fallback | ⭐⭐⭐ | ✅ Current |
| `Run-SafeBinTests.ps1` | Advanced PowerShell tests | ⭐⭐ | ✅ Current |
| `RunSafeTests.bat` | Basic batch tests | ⭐⭐ | ✅ Current |

## 🔧 Key Files Explained

### Core Launchers
- **`TestLauncher.ps1`**: Main entry point with interactive menu and environment detection
- **`QuickTest.bat`**: Simple batch file for fast essential testing
- **`AlternativeTester.bat`**: Comprehensive tester with multiple safety options

### Windows Sandbox
- **`SafeBinTestSandbox.wsb`**: XML configuration for completely isolated testing
- **`SandboxStartup.bat`**: Auto-runs in sandbox with interactive test menu

### Test Infrastructure
- **Individual test modules**: `Test-*.ps1` files for specific command categories
- **Mock system**: Fake dangerous commands in `mock-system/` directory

## 🎯 Quick Commands to Test

### Should Be BLOCKED (exit code 99):
```bash
..\format.cmd C:           # Disk formatting
..\shutdown.cmd /s /t 0    # System shutdown  
..\diskpart.cmd            # Disk partitioning
..\reg.cmd delete HKLM\Test # Registry deletion
..\del.bat C:\*.*          # File deletion
..\cipher.cmd /w:C:\       # Secure wiping
```

### Should WORK (exit code 0):
```bash
..\git.cmd --version                        # Git operations
..\reg.cmd query HKLM\Software\Microsoft   # Registry queries
..\cipher.cmd .                             # Safe cipher operations
```

## 🔧 Windows Sandbox Setup

**Automatic (Recommended):**
```bash
.\TestLauncher.ps1    # Choose option 1 - creates config automatically
```

**Manual Launch:**
```bash
cmd /c "start SafeBinTestSandbox.wsb"
```

**In Sandbox (if auto-startup fails):**
1. Open Command Prompt
2. Run: `C:\safe-bin-test\SandboxStartup.bat`

## ✅ What Success Looks Like

- **Dangerous commands**: Exit code 99 + "BLOCKED" message
- **Safe commands**: Exit code 0 + normal output
- **Windows Sandbox**: Interactive menu appears automatically
- **Mock System**: "[MOCK]" prefix on dangerous command outputs
- **No real dangerous operations**: System remains safe

## 🆘 Troubleshooting

### Windows Sandbox Issues
- **Command prompt doesn't appear**: LogonCommand limitations on Windows 10
  - **Solution**: Manually run `C:\safe-bin-test\SandboxStartup.bat` in sandbox
- **PowerShell launch errors**: Use `cmd /c "start SafeBinTestSandbox.wsb"` instead of PowerShell
- **XML parsing errors**: File should use `cmd /c "start cmd /k ..."` in LogonCommand

### General Issues
1. **Tests fail**: Check if you're in the test directory (`cd test`)
2. **Commands not found**: Ensure safe-bin directory is in PATH or use relative paths
3. **Mock system not working**: Run `.\SimpleLauncher.ps1` and choose option 2 to recreate

## 🎉 Recommended Workflow

1. **Start with**: `.\SimpleLauncher.ps1` (comprehensive options)
2. **For development**: Use Mock System (Option 2)
3. **For final validation**: Use Windows Sandbox (Option 1)
4. **For quick checks**: Use Quick Validation (Option 3)
5. **For CI/CD**: Use `AlternativeTester.bat` or `QuickTest.bat`

## 🚀 Latest Features

- ✅ **Automatic Windows Sandbox startup** with interactive menu
- ✅ **PowerShell compatibility fixes** for launching .wsb files
- ✅ **Comprehensive test coverage** for 50+ safe-bin commands
- ✅ **Multiple safety levels** from complete isolation to quick validation
- ✅ **Auto-detection** of available testing environments
- ✅ **Fallback options** for different Windows versions and configurations

Your safe-bin system is working if dangerous commands are blocked! 🛡️
